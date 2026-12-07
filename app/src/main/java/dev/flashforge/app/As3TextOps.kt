package dev.flashforge.app

data class As3TextMatch(val start: Int, val end: Int)

object As3TextOps {
    fun findMatches(text: String, query: String, caseSensitive: Boolean): List<As3TextMatch> {
        if (query.isEmpty()) return emptyList()
        val matches = mutableListOf<As3TextMatch>()
        var from = 0
        while (from <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0) break
            matches += As3TextMatch(at, at + query.length)
            from = at + query.length
        }
        return matches
    }

    fun countMatches(text: String, query: String, caseSensitive: Boolean): Int = findMatches(text, query, caseSensitive).size

    fun replaceOne(text: String, match: As3TextMatch, replacement: String): String {
        require(match.start >= 0 && match.end >= match.start && match.end <= text.length)
        return text.substring(0, match.start) + replacement + text.substring(match.end)
    }

    fun replaceAll(text: String, matches: List<As3TextMatch>, replacement: String): String {
        if (matches.isEmpty()) return text
        val out = StringBuilder(text.length)
        var cursor = 0
        matches.forEach { match ->
            require(match.start >= cursor && match.end >= match.start && match.end <= text.length)
            out.append(text, cursor, match.start)
            out.append(replacement)
            cursor = match.end
        }
        out.append(text, cursor, text.length)
        return out.toString()
    }

    fun replaceAllCounted(text: String, query: String, replacement: String, caseSensitive: Boolean): Pair<String, Int> {
        val matches = findMatches(text, query, caseSensitive)
        return replaceAll(text, matches, replacement) to matches.size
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
