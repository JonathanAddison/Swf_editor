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
}
