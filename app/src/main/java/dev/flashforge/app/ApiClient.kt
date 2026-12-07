package dev.flashforge.app

import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MultipartBody
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject
import java.net.URLEncoder
import java.util.concurrent.TimeUnit

private val jsonMedia = "application/json; charset=utf-8".toMediaType()

class ApiClient(baseUrl: String, private val apiKey: String) {
    private val base = baseUrl.trim().trimEnd('/')
    private val client = OkHttpClient.Builder()
        .connectTimeout(25, TimeUnit.SECONDS)
        .readTimeout(12, TimeUnit.MINUTES)
        .writeTimeout(3, TimeUnit.MINUTES)
        .callTimeout(13, TimeUnit.MINUTES)
        .build()

    private fun request(path: String): Request.Builder = Request.Builder()
        .url("$base$path")
        .header("X-API-Key", apiKey)
        .header("Accept", "application/json")

    private fun executeJson(request: Request): JSONObject {
        client.newCall(request).execute().use { response ->
            val body = response.body?.string().orEmpty()
            if (!response.isSuccessful) {
                val detail = runCatching { JSONObject(body).optString("detail") }.getOrDefault(body)
                throw IllegalStateException("HTTP ${response.code}: ${detail.ifBlank { response.message }}")
            }
            return JSONObject(body)
        }
    }

    fun uploadSwf(filename: String, bytes: ByteArray): JSONObject {
        val fileBody = bytes.toRequestBody("application/octet-stream".toMediaType())
        val multipart = MultipartBody.Builder().setType(MultipartBody.FORM)
            .addFormDataPart("file", filename, fileBody)
            .build()
        return executeJson(request("/api/projects").post(multipart).build())
    }

    fun loadTree(projectId: String): TreeNode {
        val json = executeJson(request("/api/projects/$projectId/tree").get().build())
        return parseNode(json.getJSONObject("tree"))
    }

    fun readFile(projectId: String, path: String): String {
        val encoded = URLEncoder.encode(path, Charsets.UTF_8.name())
        return executeJson(request("/api/projects/$projectId/file?path=$encoded").get().build())
            .optString("content")
    }

    fun saveFile(projectId: String, path: String, content: String): JSONObject {
        val body = JSONObject().put("path", path).put("content", content)
            .toString().toRequestBody(jsonMedia)
        return executeJson(request("/api/projects/$projectId/file").put(body).build())
    }

    fun search(projectId: String, query: String, caseSensitive: Boolean): SearchResponse {
        val body = JSONObject().put("query", query).put("case_sensitive", caseSensitive)
            .toString().toRequestBody(jsonMedia)
        val result = executeJson(request("/api/projects/$projectId/search").post(body).build())
        val hits = mutableListOf<SearchHit>()
        val array = result.optJSONArray("results") ?: JSONArray()
        for (i in 0 until array.length()) {
            val item = array.getJSONObject(i)
            val snippets = mutableListOf<CodePreview>()
            val matches = item.optJSONArray("matches") ?: JSONArray()
            for (j in 0 until matches.length()) {
                val match = matches.getJSONObject(j)
                snippets += CodePreview(match.optInt("line"), match.optString("preview"))
            }
            hits += SearchHit(
                path = item.optString("path"),
                name = item.optString("name"),
                count = item.optInt("count"),
                previews = snippets,
            )
        }
        return SearchResponse(
            files = result.optInt("files"),
            totalMatches = result.optInt("total_matches"),
            results = hits,
        )
    }

    fun replaceInResults(
        projectId: String,
        query: String,
        replacement: String,
        paths: List<String>,
        caseSensitive: Boolean,
    ): JSONObject {
        val jsonPaths = JSONArray().apply { paths.forEach(::put) }
        val body = JSONObject()
            .put("query", query)
            .put("replacement", replacement)
            .put("paths", jsonPaths)
            .put("case_sensitive", caseSensitive)
            .toString().toRequestBody(jsonMedia)
        return executeJson(request("/api/projects/$projectId/replace").post(body).build())
    }

    fun buildSwf(projectId: String): ByteArray {
        val req = request("/api/projects/$projectId/build")
            .header("Accept", "application/x-shockwave-flash")
            .post(ByteArray(0).toRequestBody(null))
            .build()
        client.newCall(req).execute().use { response ->
            if (!response.isSuccessful) {
                val body = response.body?.string().orEmpty()
                val detail = runCatching { JSONObject(body).optString("detail") }.getOrDefault(body)
                throw IllegalStateException("HTTP ${response.code}: ${detail.ifBlank { response.message }}")
            }
            return response.body?.bytes() ?: throw IllegalStateException("Empty SWF returned by engine")
        }
    }

    private fun parseNode(json: JSONObject): TreeNode {
        val childrenJson = json.optJSONArray("children") ?: JSONArray()
        val children = buildList {
            for (i in 0 until childrenJson.length()) add(parseNode(childrenJson.getJSONObject(i)))
        }
        return TreeNode(
            name = json.optString("name"),
            path = json.optString("path"),
            isDirectory = json.optString("kind") == "dir",
            size = json.optLong("size"),
            children = children,
        )
    }
}

data class TreeNode(
    val name: String,
    val path: String,
    val isDirectory: Boolean,
    val size: Long = 0,
    val children: List<TreeNode> = emptyList(),
)

data class CodePreview(val line: Int, val text: String)
data class SearchHit(
    val path: String,
    val name: String,
    val count: Int,
    val previews: List<CodePreview>,
)
data class SearchResponse(val files: Int, val totalMatches: Int, val results: List<SearchHit>)
