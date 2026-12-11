package dev.flashforge.app

import java.security.MessageDigest

/** Match offsets are UTF-16 indices, matching Android/Compose text-field offsets. */
data class As3TextMatch(val start: Int, val end: Int)

/**
 * Allocation-conscious ActionScript text helpers.
 *
 * Search/count/replace-all paths deliberately avoid creating one object per match. The
 * editor still asks for offsets when it needs to navigate and select individual hits.
 */
object As3TextOps {
    private val operators = arrayOf(
        ">>>=", "<<=", ">>=", "===", "!==", "??=", "...", ">>>", "::", "..",
        "<=", ">=", "==", "!=", "&&", "||", "++", "--", "+=", "-=", "*=", "/=",
        "%=", "<<", ">>", "=>", "?.", "??", "**", "&=", "|=", "^=",
    )

    fun findMatches(text: String, query: String, caseSensitive: Boolean): List<As3TextMatch> {
        if (query.isEmpty() || query.length > text.length) return emptyList()
        val matches = ArrayList<As3TextMatch>()
        var from = 0
        while (from <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0) break
            matches.add(As3TextMatch(at, at + query.length))
            // Preserve the established non-overlapping search semantics.
            from = at + query.length
        }
        return matches
    }


    /**
     * Primitive-offset variant for editor navigation. A common one-character query can have
     * hundreds of thousands of hits; IntArray avoids one Kotlin object per occurrence.
     */
    fun findMatchStarts(text: String, query: String, caseSensitive: Boolean): IntArray {
        val count = countMatches(text, query, caseSensitive)
        if (count == 0) return IntArray(0)
        val starts = IntArray(count)
        var cursor = 0
        var index = 0
        while (cursor <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = cursor, ignoreCase = !caseSensitive)
            if (at < 0) break
            starts[index++] = at
            cursor = at + query.length
        }
        return if (index == starts.size) starts else starts.copyOf(index)
    }

    /** Counts non-overlapping matches without allocating a list or As3TextMatch objects. */
    fun countMatches(text: String, query: String, caseSensitive: Boolean): Int =
        countMatchesInRange(text, query, caseSensitive, 0, text.length)

    /** Counts occurrences fully contained in [start, endExclusive), without taking a substring. */
    fun countMatchesInRange(
        text: String,
        query: String,
        caseSensitive: Boolean,
        start: Int,
        endExclusive: Int,
    ): Int {
        require(start >= 0 && endExclusive >= start && endExclusive <= text.length)
        if (query.isEmpty() || query.length > endExclusive - start) return 0
        var count = 0
        var from = start
        val lastStart = endExclusive - query.length
        while (from <= lastStart) {
            val at = text.indexOf(query, startIndex = from, ignoreCase = !caseSensitive)
            if (at < 0 || at > lastStart) break
            count++
            from = at + query.length
        }
        return count
    }

    fun replaceOne(text: String, match: As3TextMatch, replacement: String): String {
        require(match.start >= 0 && match.end >= match.start && match.end <= text.length)
        return buildString(text.length - (match.end - match.start) + replacement.length) {
            append(text, 0, match.start)
            append(replacement)
            append(text, match.end, text.length)
        }
    }

    fun replaceAll(text: String, matches: List<As3TextMatch>, replacement: String): String {
        if (matches.isEmpty()) return text
        var resultLength = text.length.toLong()
        var cursor = 0
        matches.forEach { match ->
            require(match.start >= cursor && match.end >= match.start && match.end <= text.length)
            resultLength += replacement.length.toLong() - (match.end - match.start).toLong()
            cursor = match.end
        }
        require(resultLength in 0..Int.MAX_VALUE.toLong()) { "Replacement result is too large" }

        val out = StringBuilder(resultLength.toInt())
        cursor = 0
        matches.forEach { match ->
            out.append(text, cursor, match.start)
            out.append(replacement)
            cursor = match.end
        }
        out.append(text, cursor, text.length)
        return out.toString()
    }

    /**
     * Stable lexical fingerprint for validating an imported AS3 file after FFDec re-decompiles
     * the rebuilt SWF. Whitespace/comments are ignored, while token boundaries, identifiers,
     * operators, numbers and quoted strings remain significant.
     *
     * Tokens are fed directly into SHA-256 using length-prefixed UTF-16 code units. This avoids
     * retaining a potentially enormous List<String> and a second joined copy of the source.
     */
    fun semanticFingerprint(source: String): String {
        val digest = MessageDigest.getInstance("SHA-256")

        fun addToken(start: Int, end: Int) {
            val length = end - start
            digest.update((length ushr 24).toByte())
            digest.update((length ushr 16).toByte())
            digest.update((length ushr 8).toByte())
            digest.update(length.toByte())
            for (index in start until end) {
                val code = source[index].code
                digest.update((code ushr 8).toByte())
                digest.update(code.toByte())
            }
        }

        var i = 0
        while (i < source.length) {
            val c = source[i]
            when {
                c.isWhitespace() -> i++
                c == '/' && source.getOrNull(i + 1) == '/' -> {
                    i += 2
                    while (i < source.length && source[i] != '\n') i++
                }
                c == '/' && source.getOrNull(i + 1) == '*' -> {
                    i += 2
                    while (i + 1 < source.length && !(source[i] == '*' && source[i + 1] == '/')) i++
                    i = (i + 2).coerceAtMost(source.length)
                }
                c == '\'' || c == '"' -> {
                    val start = i++
                    var escaped = false
                    while (i < source.length) {
                        val next = source[i++]
                        if (escaped) escaped = false
                        else if (next == '\\') escaped = true
                        else if (next == c) break
                    }
                    addToken(start, i)
                }
                c == '_' || c == '$' || c.isLetter() -> {
                    val start = i++
                    while (i < source.length) {
                        val next = source[i]
                        if (next == '_' || next == '$' || next.isLetterOrDigit()) i++ else break
                    }
                    addToken(start, i)
                }
                c.isDigit() -> {
                    val start = i++
                    while (i < source.length) {
                        val next = source[i]
                        if (next.isLetterOrDigit() || next == '_' || next == '.') i++ else break
                    }
                    addToken(start, i)
                }
                else -> {
                    val operator = operators.firstOrNull { source.startsWith(it, i) }
                    val start = i
                    i += operator?.length ?: 1
                    addToken(start, i)
                }
            }
        }

        val bytes = digest.digest()
        val hex = "0123456789abcdef"
        return buildString(bytes.size * 2) {
            bytes.forEach { byte ->
                val value = byte.toInt() and 0xff
                append(hex[value ushr 4])
                append(hex[value and 0x0f])
            }
        }
    }


    /** Replaces matches described by primitive start offsets without allocating match objects. */
    fun replaceAllFromOffsets(
        text: String,
        starts: IntArray,
        matchLength: Int,
        replacement: String,
    ): String {
        if (starts.isEmpty()) return text
        require(matchLength > 0)
        var cursor = 0
        var resultLength = text.length.toLong()
        for (start in starts) {
            val end = start.toLong() + matchLength
            require(start >= cursor && end <= text.length.toLong())
            resultLength += replacement.length.toLong() - matchLength.toLong()
            cursor = end.toInt()
        }
        require(resultLength in 0..Int.MAX_VALUE.toLong()) { "Replacement result is too large" }

        val out = StringBuilder(resultLength.toInt())
        cursor = 0
        for (start in starts) {
            out.append(text, cursor, start)
            out.append(replacement)
            cursor = start + matchLength
        }
        out.append(text, cursor, text.length)
        return out.toString()
    }

    /** Replace-all in one pass; avoids the temporary list of every match offset. */
    fun replaceAllCounted(
        text: String,
        query: String,
        replacement: String,
        caseSensitive: Boolean,
    ): Pair<String, Int> {
        if (query.isEmpty() || query.length > text.length) return text to 0
        var resultLength = text.length.toLong()
        var count = 0
        var cursor = 0
        while (cursor <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = cursor, ignoreCase = !caseSensitive)
            if (at < 0) break
            count++
            resultLength += replacement.length.toLong() - query.length.toLong()
            cursor = at + query.length
        }
        if (count == 0) return text to 0
        require(resultLength in 0..Int.MAX_VALUE.toLong()) { "Replacement result is too large" }

        val out = StringBuilder(resultLength.toInt())
        cursor = 0
        while (cursor <= text.length - query.length) {
            val at = text.indexOf(query, startIndex = cursor, ignoreCase = !caseSensitive)
            if (at < 0) break
            out.append(text, cursor, at)
            out.append(replacement)
            cursor = at + query.length
        }
        out.append(text, cursor, text.length)
        return out.toString() to count
    }
}
