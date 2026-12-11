package dev.flashforge.app

data class As3TextMatch(val start: Int, val end: Int)

/** Line-oriented narrowing of an executed search: kept line indices plus the query-occurrence count on them. */
data class FilteredLines(val count: Int, val lines: List<Int>)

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

    fun countMatches(text: String, query: String, caseSensitive: Boolean): Int {
        var count = 0
        forEachMatch(text, query, caseSensitive, 0, text.length) { count++ }
        return count
    }

    /**
     * Counts non-overlapping matches fully inside [from, to) without allocating match objects.
     * A match belongs to the range only when it ends at or before `to`.
     */
    fun countMatchesIn(text: String, query: String, caseSensitive: Boolean, from: Int, to: Int): Int {
        var count = 0
        forEachMatch(text, query, caseSensitive, from, to) { count++ }
        return count
    }

    private inline fun forEachMatch(text: String, query: String, caseSensitive: Boolean, from: Int, to: Int, onMatch: (Int) -> Unit) {
        if (query.isEmpty() || to - from < query.length) return
        val limit = to - query.length
        var at = from
        while (at <= limit) {
            val hit = text.indexOf(query, startIndex = at, ignoreCase = !caseSensitive)
            if (hit < 0 || hit > limit) break
            onMatch(hit)
            at = hit + query.length
        }
    }

    /**
     * Start offsets of every '\n'-delimited line, allocation-light (growable IntArray, no boxing).
     * Always contains at least offset 0. A trailing '\n' produces a final empty line, matching
     * String.lines() semantics. Line i spans [starts[i], lineEnd(text, starts, i)).
     */
    fun lineStarts(text: String): IntArray {
        var starts = IntArray(64)
        var size = 1
        var i = 0
        while (i < text.length) {
            if (text[i] == '\n') {
                if (size == starts.size) starts = starts.copyOf(size * 2)
                starts[size++] = i + 1
            }
            i++
        }
        return starts.copyOf(size)
    }

    /** Exclusive end of a line, excluding the '\n' and a trailing '\r' so CRLF files behave like LF files. */
    fun lineEnd(text: String, starts: IntArray, line: Int): Int {
        var end = if (line + 1 < starts.size) starts[line + 1] - 1 else text.length
        if (end > starts[line] && text[end - 1] == '\r') end--
        return end
    }

    /**
     * "Search within results" semantics. A result line is kept when it contains the executed
     * query AND the filter text. When the filter occurs in the file path, every query line of
     * that file is kept (path filtering). The returned count is the number of query occurrences
     * on kept lines, so the badge, the previews and Replace All agree exactly.
     *
     * Line-oriented by design: a query that itself spans multiple lines cannot match a single
     * line and therefore yields no filtered results; use the unfiltered search for such queries.
     */
    fun filterResultLines(text: String, path: String, query: String, filter: String, caseSensitive: Boolean): FilteredLines {
        if (query.isEmpty()) return FilteredLines(0, emptyList())
        val starts = lineStarts(text)
        val pathKeepsAll = path.isNotEmpty() && filter.isNotEmpty() && path.indexOf(filter, ignoreCase = !caseSensitive) >= 0
        var count = 0
        val kept = ArrayList<Int>()
        for (line in starts.indices) {
            val from = starts[line]
            val to = lineEnd(text, starts, line)
            val n = countMatchesIn(text, query, caseSensitive, from, to)
            if (n == 0) continue
            if (filter.isEmpty() || pathKeepsAll || countMatchesIn(text, filter, caseSensitive, from, to) > 0) {
                count += n
                kept.add(line)
            }
        }
        return FilteredLines(count, kept)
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

    /**
     * Stable lexical fingerprint for validating an imported AS3 file after FFDec
     * decompiles the rebuilt SWF again. Whitespace and comments are ignored, but
     * identifiers, operators, numeric literals and quoted strings remain distinct.
     */
    fun semanticFingerprint(source: String): String {
        val tokens = ArrayList<String>(source.length / 5)
        val operators = listOf(
            ">>>=", "<<=", ">>=", "===", "!==", "??=", "...", ">>>", "::", "..",
            "<=", ">=", "==", "!=", "&&", "||", "++", "--", "+=", "-=", "*=", "/=",
            "%=", "<<", ">>", "=>", "?.", "??", "**", "&=", "|=", "^=",
        )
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
                val operator = operators.firstOrNull { source.startsWith(it, i) }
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

    /**
     * Replace All restricted to the lines kept by [filterResultLines]. A null/empty filter is
     * the classic whole-text Replace All (cross-line matches included). The returned count is
     * guaranteed to equal the filtered preview count, so the UI badge never lies about edits.
     */
    fun replaceAllFiltered(
        text: String,
        path: String,
        query: String,
        filter: String?,
        replacement: String,
        caseSensitive: Boolean,
    ): Pair<String, Int> {
        if (filter.isNullOrEmpty()) return replaceAllCounted(text, query, replacement, caseSensitive)
        val kept = filterResultLines(text, path, query, filter, caseSensitive)
        if (kept.count == 0) return text to 0
        val starts = lineStarts(text)
        val keptSet = kept.lines.toHashSet()
        val out = StringBuilder(text.length)
        var cursor = 0
        var replaced = 0
        for (line in starts.indices) {
            if (line !in keptSet) continue
            val from = starts[line]
            val to = lineEnd(text, starts, line)
            var at = from
            val limit = to - query.length
            while (at <= limit) {
                val hit = text.indexOf(query, startIndex = at, ignoreCase = !caseSensitive)
                if (hit < 0 || hit > limit) break
                out.append(text, cursor, hit)
                out.append(replacement)
                cursor = hit + query.length
                at = cursor
                replaced++
            }
        }
        out.append(text, cursor, text.length)
        check(replaced == kept.count) { "Filtered replacement count drifted from the preview count" }
        return out.toString() to replaced
    }
}
