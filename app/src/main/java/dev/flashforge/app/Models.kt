package dev.flashforge.app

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
