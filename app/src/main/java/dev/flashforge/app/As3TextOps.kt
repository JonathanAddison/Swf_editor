package dev.flashforge.app

data class As3TextMatch(val start: Int, val end: Int)

/** Result of scanning one AS3 file for a search query (no per-line allocations). */
data class As3SearchSummary(val count: Int, val previews: List<CodePreview>)

object As3TextOps {
    /**
     * Non-overlapping matches in document order. [limit] bounds the work and the memory for
     * very common queries (for example a single letter in a 3 MiB file).
     */
    fun findMatches(text: String, query: String, caseSensitive: Boolean, limit: Int = Int.MAX_VALUE): List<As3TextMatch> {
        if (query.isEmpty() || limit <= 0) return emptyList()
        val matches = ArrayList<As3TextMatch>()
        var from = 0
        while (from <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0) break
            matches += As3TextMatch(at, at + query.length)
            if (matches.size >= limit) break
            from = at + query.length
        }
        return matches
    }

    /** Counts non-overlapping matches without materialising them. */
    fun countMatches(text: String, query: String, caseSensitive: Boolean): Int {
        if (query.isEmpty()) return 0
        var count = 0
        var from = 0
        while (from <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0) break
            count++
            from = at + query.length
        }
        return count
    }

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

    /** Number of lines as an editor shows them: one more than the number of line feeds. */
    fun countLines(text: String): Int {
        var lines = 1
        for (index in 0 until text.length) if (text[index] == '\n') lines++
        return lines
    }

    /** Start offset of every line (offset 0 is always the first line). */
    fun lineStarts(text: String): IntArray {
        var count = 1
        for (index in 0 until text.length) if (text[index] == '\n') count++
        val starts = IntArray(count)
        var line = 1
        for (index in 0 until text.length) {
            if (text[index] == '\n') starts[line++] = index + 1
        }
        return starts
    }

    /**
     * Single pass over [text]: counts every non-overlapping match and builds the first
     * [maxPreviews] line previews (the matching line plus one line of context on each side).
     *
     * The old implementation split the whole file into lines and rescanned each line, which
     * allocated one String per line for every matching file. Output is identical for queries
     * that do not contain a line feed.
     */
    fun searchText(text: String, query: String, caseSensitive: Boolean, maxPreviews: Int): As3SearchSummary {
        if (query.isEmpty()) return As3SearchSummary(0, emptyList())
        var count = 0
        var from = 0
        var lastPreviewLineStart = -1
        var linePos = 0      // text[0 until linePos] has been scanned for line feeds
        var lineNumber = 1   // 1-based number of the line that starts at linePos
        var previews: ArrayList<CodePreview>? = null
        val lastStart = text.length - query.length
        while (from <= lastStart) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0) break
            count++
            if (maxPreviews > 0 && (previews == null || previews.size < maxPreviews)) {
                val lineStart = text.lastIndexOf('\n', at - 1) + 1
                if (lineStart != lastPreviewLineStart) {
                    lastPreviewLineStart = lineStart
                    while (linePos < lineStart) {
                        if (text[linePos] == '\n') lineNumber++
                        linePos++
                    }
                    if (previews == null) previews = ArrayList(maxPreviews.coerceAtMost(8))
                    previews += buildPreview(text, lineStart, lineNumber, query, caseSensitive)
                }
            }
            from = at + query.length
        }
        return As3SearchSummary(count, previews ?: emptyList())
    }

    private fun buildPreview(text: String, lineStart: Int, lineNumber: Int, query: String, caseSensitive: Boolean): CodePreview {
        var lineEnd = text.indexOf('\n', lineStart)
        if (lineEnd < 0) lineEnd = text.length
        val snippet = StringBuilder(256)
        if (lineStart > 0) {
            val previousStart = text.lastIndexOf('\n', lineStart - 2) + 1
            snippet.append("  ").append(lineNumber - 1).append(": ")
                .append(previewLine(text.substring(previousStart, lineStart - 1), query, caseSensitive)).append('\n')
        }
        snippet.append("› ").append(lineNumber).append(": ")
            .append(previewLine(text.substring(lineStart, lineEnd), query, caseSensitive))
        if (lineEnd < text.length) {
            val nextStart = lineEnd + 1
            var nextEnd = text.indexOf('\n', nextStart)
            if (nextEnd < 0) nextEnd = text.length
            snippet.append('\n').append("  ").append(lineNumber + 1).append(": ")
                .append(previewLine(text.substring(nextStart, nextEnd), query, caseSensitive))
        }
        return CodePreview(lineNumber, snippet.toString())
    }

    fun previewLine(line: String, query: String, caseSensitive: Boolean): String {
        val index = line.indexOf(query, ignoreCase = !caseSensitive)
        if (index < 0) return line.take(220)
        val start = (index - 88).coerceAtLeast(0)
        val end = (index + query.length + 112).coerceAtMost(line.length)
        return (if (start > 0) "…" else "") + line.substring(start, end) + (if (end < line.length) "…" else "")
    }

    private const val OPERATOR_FIRST_CHARS = ">=<!?.:&|+-*/%^"

    private val operators = listOf(
        ">>>=", "<<=", ">>=", "===", "!==", "??=", "...", ">>>", "::", "..",
        "<=", ">=", "==", "!=", "&&", "||", "++", "--", "+=", "-=", "*=", "/=",
        "%=", "<<", ">>", "=>", "?.", "??", "**", "&=", "|=", "^=",
    )

    /**
     * Stable lexical fingerprint for validating an imported AS3 file after FFDec
     * decompiles the rebuilt SWF again. Whitespace and comments are ignored, but
     * identifiers, operators, numeric literals and quoted strings remain distinct.
     */
    fun semanticFingerprint(source: String): String {
        val tokens = ArrayList<String>(source.length / 5)
        var i = 0
        while (i < source.length) {
            val c = source[i]
            if (c.isWhitespace()) {
                i++
            } else if (c == '/' && source.getOrNull(i + 1) == '/') {
                i += 2
                while (i < source.length && source[i] != '\n') i++
            } else if (c == '/' && source.getOrNull(i + 1) == '*') {
                i += 2
                while (i + 1 < source.length && !(source[i] == '*' && source[i + 1] == '/')) i++
                i = (i + 2).coerceAtMost(source.length)
            } else if (c == '\'' || c == '"') {
                val quote = c
                val start = i++
                var escaped = false
                while (i < source.length) {
                    val next = source[i++]
                    if (escaped) escaped = false
                    else if (next == '\\') escaped = true
                    else if (next == quote) break
                }
                tokens += source.substring(start, i)
            } else if (c == '_' || c == '$' || c.isLetter()) {
                val start = i++
                while (i < source.length) {
                    val next = source[i]
                    if (next == '_' || next == '$' || next.isLetterOrDigit()) i++ else break
                }
                tokens += source.substring(start, i)
            } else if (c.isDigit()) {
                val start = i++
                while (i < source.length) {
                    val next = source[i]
                    if (next.isLetterOrDigit() || next == '_' || next == '.') i++ else break
                }
                tokens += source.substring(start, i)
            } else {
                val operator = if (OPERATOR_FIRST_CHARS.indexOf(c) >= 0) {
                    operators.firstOrNull { source.startsWith(it, i) }
                } else null
                if (operator != null) {
                    tokens += operator
                    i += operator.length
                } else {
                    tokens += c.toString()
                    i++
                }
            }
        }
        return tokens.joinToString("\u001F")
    }

    fun replaceAllCounted(text: String, query: String, replacement: String, caseSensitive: Boolean): Pair<String, Int> {
        val matches = findMatches(text, query, caseSensitive)
        return replaceAll(text, matches, replacement) to matches.size
    }
}
