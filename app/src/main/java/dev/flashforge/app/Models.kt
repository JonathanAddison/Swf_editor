package dev.flashforge.app

import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.Saver

/**
 * Editor text lives in a stable state holder so typing invalidates the editor and draft-save
 * sidecar, not the entire workspace screen. The parent only observes its separate dirty flag.
 */
@Stable
class EditorTextState(initialText: String = "") {
    var text: String by mutableStateOf(initialText)
        private set

    fun update(value: String) {
        text = value
    }

    companion object {
        /** Retains lightweight text inputs across Activity recreation without lifting them to root reads. */
        val Saver: Saver<EditorTextState, String> = Saver(
            save = { it.text },
            restore = { EditorTextState(it) },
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
data class SearchHit(val path: String, val name: String, val count: Int, val previews: List<CodePreview>)
data class SearchResponse(val files: Int, val totalMatches: Int, val results: List<SearchHit>)


/** Hierarchical projection of flat search hits; directory nodes are stable by relative path. */
data class SearchTreeNode(
    val name: String,
    val path: String,
    val isDirectory: Boolean,
    val hit: SearchHit? = null,
    val children: List<SearchTreeNode> = emptyList(),
)

fun buildSearchTree(hits: List<SearchHit>): List<SearchTreeNode> {
    class MutableNode(val name: String, val path: String, val directory: Boolean) {
        val children = linkedMapOf<String, MutableNode>()
        var hit: SearchHit? = null
    }
    val roots = linkedMapOf<String, MutableNode>()
    for (hit in hits) {
        val parts = hit.path.replace('\\', '/').split('/').filter { it.isNotBlank() && it != "." && it != ".." }
        if (parts.isEmpty()) continue
        var parent: MutableNode? = null
        var currentPath = ""
        parts.forEachIndexed { index, part ->
            currentPath = if (currentPath.isEmpty()) part else "$currentPath/$part"
            val isDirectory = index < parts.lastIndex
            val bucket = if (parent == null) roots else parent!!.children
            val node = bucket.getOrPut(part) { MutableNode(part, currentPath, isDirectory) }
            if (!isDirectory) node.hit = hit
            parent = node
        }
    }
    fun freeze(node: MutableNode): SearchTreeNode {
        val children = node.children.values
            .sortedWith(compareBy<MutableNode>({ !it.directory }, { it.name.lowercase() }))
            .map(::freeze)
        return SearchTreeNode(node.name, node.path, node.directory, node.hit, children)
    }
    return roots.values
        .sortedWith(compareBy<MutableNode>({ !it.directory }, { it.name.lowercase() }))
        .map(::freeze)
}


/** Flat visible rows for LazyColumn; collapsed descendants are omitted. */
data class VisibleTreeRow(val node: TreeNode, val depth: Int)
data class VisibleSearchTreeRow(val node: SearchTreeNode, val depth: Int)

fun visibleTreeRows(roots: List<TreeNode>, expandedPaths: Set<String>): List<VisibleTreeRow> {
    val result = ArrayList<VisibleTreeRow>()
    fun visit(node: TreeNode, depth: Int) {
        result += VisibleTreeRow(node, depth)
        if (node.isDirectory && node.path in expandedPaths) {
            node.children.forEach { visit(it, depth + 1) }
        }
    }
    roots.forEach { visit(it, 0) }
    return result
}

fun visibleSearchTreeRows(roots: List<SearchTreeNode>, expandedPaths: Set<String>): List<VisibleSearchTreeRow> {
    val result = ArrayList<VisibleSearchTreeRow>()
    fun visit(node: SearchTreeNode, depth: Int) {
        result += VisibleSearchTreeRow(node, depth)
        if (node.isDirectory && node.path in expandedPaths) {
            node.children.forEach { visit(it, depth + 1) }
        }
    }
    roots.forEach { visit(it, 0) }
    return result
}

/** Expands all ancestors so a fresh search exposes its matching files immediately. */
fun searchDirectoryPaths(hits: List<SearchHit>): Set<String> {
    val result = linkedSetOf("scripts")
    for (hit in hits) {
        val parts = hit.path.replace('\\', '/').split('/').filter { it.isNotBlank() }
        var current = ""
        for (part in parts.dropLast(1)) {
            current = if (current.isEmpty()) part else "$current/$part"
            result += current
        }
    }
    return result
}
