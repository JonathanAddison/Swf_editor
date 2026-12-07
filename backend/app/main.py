from __future__ import annotations

import hmac
import os
import re
import shutil
import subprocess
import uuid
from pathlib import Path, PurePosixPath
from threading import BoundedSemaphore, RLock
from typing import Any

from fastapi import Depends, FastAPI, File, Header, HTTPException, UploadFile
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field

APP_ROOT = Path(os.getenv("DATA_DIR", "/data/projects")).resolve()
FFDEC_JAR = Path(os.getenv("FFDEC_JAR", "/opt/ffdec/ffdec.jar"))
API_KEY = os.getenv("API_KEY", "")
MAX_UPLOAD_BYTES = int(os.getenv("MAX_UPLOAD_BYTES", str(100 * 1024 * 1024)))
FFDEC_TIMEOUT = int(os.getenv("FFDEC_TIMEOUT_SECONDS", "600"))

APP_ROOT.mkdir(parents=True, exist_ok=True)
app = FastAPI(title="FlashForge FFDec Engine", version="1.0.0")
_project_locks: dict[str, RLock] = {}
_ffdec_semaphore = BoundedSemaphore(1)


class SearchRequest(BaseModel):
    query: str = Field(min_length=1, max_length=200)
    case_sensitive: bool = False


class ReplaceRequest(BaseModel):
    query: str = Field(min_length=1, max_length=200)
    replacement: str = Field(max_length=20_000)
    paths: list[str] = Field(min_length=1, max_length=5_000)
    case_sensitive: bool = False


class SaveFileRequest(BaseModel):
    path: str = Field(min_length=1, max_length=1_024)
    content: str = Field(max_length=2_000_000)


def require_api_key(x_api_key: str | None = Header(default=None)) -> None:
    if not API_KEY:
        raise HTTPException(status_code=503, detail="API_KEY is not configured on the engine")
    if not x_api_key or not hmac.compare_digest(x_api_key, API_KEY):
        raise HTTPException(status_code=401, detail="Invalid API key")


def project_dir(project_id: str) -> Path:
    if not re.fullmatch(r"[0-9a-f]{32}", project_id):
        raise HTTPException(status_code=404, detail="Project not found")
    root = (APP_ROOT / project_id).resolve()
    if not root.is_relative_to(APP_ROOT) or not root.is_dir():
        raise HTTPException(status_code=404, detail="Project not found")
    return root


def safe_project_path(root: Path, relative: str) -> Path:
    # Paths are always POSIX-style in the API, regardless of host OS.
    pure = PurePosixPath(relative)
    if pure.is_absolute() or not pure.parts or any(part in ("", ".", "..") for part in pure.parts):
        raise HTTPException(status_code=400, detail="Invalid relative path")
    candidate = (root / Path(*pure.parts)).resolve()
    if not candidate.is_relative_to(root.resolve()):
        raise HTTPException(status_code=400, detail="Path escapes project directory")
    return candidate


def run_ffdec(*args: str) -> subprocess.CompletedProcess[str]:
    if not FFDEC_JAR.is_file():
        raise HTTPException(status_code=503, detail=f"FFDec jar not found: {FFDEC_JAR}")
    command = [
        "java", "-Xms128m", "-Xmx2g", "-Djava.awt.headless=true",
        "-jar", str(FFDEC_JAR), "-cli", *args,
    ]
    try:
        with _ffdec_semaphore:
            result = subprocess.run(
                command,
                capture_output=True,
                text=True,
                errors="replace",
                timeout=FFDEC_TIMEOUT,
                check=False,
                cwd=str(APP_ROOT),
            )
    except subprocess.TimeoutExpired as exc:
        raise HTTPException(status_code=504, detail="FFDec operation timed out") from exc
    if result.returncode != 0:
        diagnostic = (result.stderr or result.stdout or "FFDec failed")[-6_000:]
        raise HTTPException(status_code=422, detail=diagnostic)
    return result


def scripts_root(root: Path) -> Path:
    folder = root / "export" / "scripts"
    if not folder.is_dir():
        raise HTTPException(status_code=422, detail="FFDec did not create an AS3 scripts folder")
    return folder


def as_files(root: Path) -> list[Path]:
    base = scripts_root(root)
    return sorted(p for p in base.rglob("*.as") if p.is_file() and p.stat().st_size <= 3_000_000)


def tree_node(path: Path, export_root: Path) -> dict[str, Any]:
    rel = path.relative_to(export_root).as_posix()
    if path.is_dir():
        children = [tree_node(child, export_root) for child in sorted(path.iterdir(), key=lambda p: (p.is_file(), p.name.lower()))]
        return {"name": path.name, "path": rel, "kind": "dir", "children": children}
    return {"name": path.name, "path": rel, "kind": "file", "size": path.stat().st_size}


def preview_line(line: str, query: str, case_sensitive: bool, limit: int = 220) -> str:
    haystack = line if case_sensitive else line.lower()
    needle = query if case_sensitive else query.lower()
    at = haystack.find(needle)
    if at < 0:
        return line[:limit]
    left = max(0, at - 88)
    right = min(len(line), at + len(query) + 112)
    snippet = line[left:right]
    if left:
        snippet = "…" + snippet
    if right < len(line):
        snippet += "…"
    return snippet[:limit]


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "engine": "FFDec", "version": "26.6.0"}


@app.post("/api/projects", dependencies=[Depends(require_api_key)])
def create_project(file: UploadFile = File(...)) -> dict[str, Any]:
    filename = Path(file.filename or "input.swf").name
    if not filename.lower().endswith(".swf"):
        raise HTTPException(status_code=415, detail="Please upload an SWF file")

    payload = file.file.read(MAX_UPLOAD_BYTES + 1)
    if not payload:
        raise HTTPException(status_code=400, detail="The uploaded file is empty")
    if len(payload) > MAX_UPLOAD_BYTES:
        raise HTTPException(status_code=413, detail=f"SWF exceeds {MAX_UPLOAD_BYTES // (1024 * 1024)} MB limit")
    if not payload.startswith((b"FWS", b"CWS", b"ZWS")):
        raise HTTPException(status_code=415, detail="The file header is not a valid SWF signature")

    project_id = uuid.uuid4().hex
    root = APP_ROOT / project_id
    root.mkdir(mode=0o700)
    (root / "source.swf").write_bytes(payload)
    export_root = root / "export"
    export_root.mkdir()
    try:
        # FFDec emits export/scripts/<package>/<Class>.as.
        run_ffdec("-export", "script", str(export_root), str(root / "source.swf"))
        scripts_root(root)
    except Exception:
        shutil.rmtree(root, ignore_errors=True)
        raise

    _project_locks[project_id] = RLock()
    files = as_files(root)
    return {
        "project_id": project_id,
        "name": filename,
        "script_files": len(files),
        "tree": tree_node(scripts_root(root), export_root),
    }


@app.get("/api/projects/{project_id}/tree", dependencies=[Depends(require_api_key)])
def get_tree(project_id: str) -> dict[str, Any]:
    root = project_dir(project_id)
    return {"tree": tree_node(scripts_root(root), root / "export")}


@app.get("/api/projects/{project_id}/file", dependencies=[Depends(require_api_key)])
def read_file(project_id: str, path: str) -> dict[str, Any]:
    root = project_dir(project_id)
    target = safe_project_path(root / "export", path)
    if target.suffix.lower() != ".as" or not target.is_file():
        raise HTTPException(status_code=404, detail="ActionScript file not found")
    if target.stat().st_size > 2_000_000:
        raise HTTPException(status_code=413, detail="File is too large for the mobile editor")
    return {"path": path, "content": target.read_text(encoding="utf-8", errors="replace")}


@app.put("/api/projects/{project_id}/file", dependencies=[Depends(require_api_key)])
def save_file(project_id: str, body: SaveFileRequest) -> dict[str, Any]:
    root = project_dir(project_id)
    target = safe_project_path(root / "export", body.path)
    if target.suffix.lower() != ".as" or not target.is_file():
        raise HTTPException(status_code=404, detail="ActionScript file not found")
    lock = _project_locks.setdefault(project_id, RLock())
    with lock:
        temp = target.with_suffix(target.suffix + ".tmp")
        temp.write_text(body.content, encoding="utf-8", newline="")
        temp.replace(target)
    return {"saved": True, "path": body.path, "bytes": target.stat().st_size}


@app.post("/api/projects/{project_id}/search", dependencies=[Depends(require_api_key)])
def search_project(project_id: str, body: SearchRequest) -> dict[str, Any]:
    root = project_dir(project_id)
    needle = body.query if body.case_sensitive else body.query.lower()
    results: list[dict[str, Any]] = []
    total_hits = 0
    for path in as_files(root):
        text = path.read_text(encoding="utf-8", errors="replace")
        haystack = text if body.case_sensitive else text.lower()
        count = haystack.count(needle)
        if not count:
            continue
        total_hits += count
        matches: list[dict[str, Any]] = []
        for line_number, line in enumerate(text.splitlines(), start=1):
            line_haystack = line if body.case_sensitive else line.lower()
            if needle in line_haystack:
                matches.append({
                    "line": line_number,
                    "preview": preview_line(line, body.query, body.case_sensitive),
                })
                if len(matches) == 3:
                    break
        relative = path.relative_to(root / "export").as_posix()
        results.append({
            "path": relative,
            "name": path.name,
            "count": count,
            "matches": matches,
        })
    return {"query": body.query, "files": len(results), "total_matches": total_hits, "results": results}


@app.post("/api/projects/{project_id}/replace", dependencies=[Depends(require_api_key)])
def replace_in_results(project_id: str, body: ReplaceRequest) -> dict[str, Any]:
    root = project_dir(project_id)
    needle = body.query if body.case_sensitive else body.query.lower()
    lock = _project_locks.setdefault(project_id, RLock())
    changed_files = 0
    total_replacements = 0
    with lock:
        for relative in sorted(set(body.paths)):
            target = safe_project_path(root / "export", relative)
            if target.suffix.lower() != ".as" or not target.is_file():
                continue
            original = target.read_text(encoding="utf-8", errors="replace")
            if body.case_sensitive:
                count = original.count(body.query)
                updated = original.replace(body.query, body.replacement)
            else:
                pattern = re.compile(re.escape(body.query), re.IGNORECASE)
                updated, count = pattern.subn(lambda _match: body.replacement, original)
            if count:
                temp = target.with_suffix(target.suffix + ".tmp")
                temp.write_text(updated, encoding="utf-8", newline="")
                temp.replace(target)
                changed_files += 1
                total_replacements += count
    return {"changed_files": changed_files, "replacements": total_replacements}


@app.post("/api/projects/{project_id}/build", dependencies=[Depends(require_api_key)])
def build_swf(project_id: str) -> FileResponse:
    root = project_dir(project_id)
    output = root / "rebuilt.swf"
    lock = _project_locks.setdefault(project_id, RLock())
    with lock:
        # importScript expects a directory containing the "scripts" subfolder.
        run_ffdec("-importScript", str(root / "source.swf"), str(output), str(root / "export"))
        if not output.is_file() or output.stat().st_size < 8:
            raise HTTPException(status_code=422, detail="FFDec did not produce a valid output SWF")
    return FileResponse(
        output,
        media_type="application/x-shockwave-flash",
        filename="flashforge_rebuilt.swf",
    )


@app.delete("/api/projects/{project_id}", dependencies=[Depends(require_api_key)])
def delete_project(project_id: str) -> dict[str, bool]:
    root = project_dir(project_id)
    shutil.rmtree(root)
    _project_locks.pop(project_id, None)
    return {"deleted": True}
