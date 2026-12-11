package dev.flashforge.app

/**
 * Pure-Kotlin AS3 lexer used by the editor's background highlighter. It has no
 * Android or Compose dependency so it can be unit-tested on the JVM and run on
 * Dispatchers.Default. Colors are plain ARGB longs; the UI maps them to SpanStyle.
 *
 * Contract: spans are sorted, non-overlapping, inside [0, source.length), and the
 * produced AnnotatedString keeps a strict 1:1 offset mapping (no text is changed).
 */
data class As3SyntaxSpan(val start: Int, val end: Int, val argb: Long, val bold: Boolean)

data class As3SyntaxAnalysis(val spans: List<As3SyntaxSpan>, val lineCount: Int)

object As3SyntaxLexer {
    /** Above this size the editor stays fully usable but renders plain text (no spans). */
    const val MAX_HIGHLIGHT_CHARS = 300_000

    private const val CANCELLATION_CHECK_INTERVAL = 16_384

    private val KEYWORDS = setOf(
        "package", "import", "class", "interface", "extends", "implements", "function", "var", "const",
        "public", "private", "protected", "internal", "static", "override", "final", "dynamic", "native",
        "get", "set", "return", "if", "else", "switch", "case", "default", "for", "each", "while",
        "do", "break", "continue", "try", "catch", "finally", "throw", "new", "delete", "typeof", "is",
        "as", "in", "instanceof", "include", "use", "namespace", "with", "super", "this", "void",
        "arguments", "rest", "param", "prototype", "CONFIG",
    )
    private val TYPES = setOf(
        "String", "Boolean", "int", "uint", "Number", "Object", "Array", "Vector", "XML", "XMLList",
        "Date", "Class", "RegExp", "Function", "ByteArray", "Error", "Namespace", "QName", "Dictionary",
        "MovieClip", "Sprite", "DisplayObject", "Event", "MouseEvent", "KeyboardEvent",
    )
    private val CONSTANTS = setOf("true", "false", "null", "undefined", "NaN", "Infinity")
    private val METADATA = setOf(
        "Bindable", "Embed", "Event", "DefaultProperty", "ArrayElementType", "RemoteClass", "Transient",
        "Inspectable", "SkinPart", "PostConstruct", "PreDestroy", "Inject", "Resource", "SWF",
    )

    const val COLOR_COMMENT = 0xFF86A2BCL
    const val COLOR_STRING = 0xFFC8F28BL
    const val COLOR_NUMBER = 0xFFFFC66DL
    const val COLOR_KEYWORD = 0xFFD7AEFFL
    const val COLOR_TYPE = 0xFF75E6F3L
    const val COLOR_CONSTANT = 0xFFFF9BC9L
    const val COLOR_METADATA = 0xFFFFD27AL
    const val COLOR_FUNCTION = 0xFF8CCBFFL

    /** Allocation-free line count; identical to String.lines().size including a trailing empty line. */
    fun countLines(source: String): Int {
        var lines = 1
        for (i in source.indices) if (source[i] == '\n') lines++
        return lines
    }

    private fun isIdentifierStart(c: Char) = c == '_' || c == '$' || c.isLetter()
    private fun isIdentifierPart(c: Char) = isIdentifierStart(c) || c.isDigit()

    private fun startsMetadataAnnotation(source: String, offset: Int): Boolean {
        var cursor = offset + 1
        while (cursor < source.length && source[cursor].isWhitespace()) cursor++
        if (cursor >= source.length || !isIdentifierStart(source[cursor])) return false
        val start = cursor++
        while (cursor < source.length && isIdentifierPart(source[cursor])) cursor++
        return source.substring(start, cursor) in METADATA
    }

    /**
     * Single-pass lexer. Returns null when the document exceeds [MAX_HIGHLIGHT_CHARS]
     * (plain-text mode) or when [isCancelled] reports cancellation; the caller then
     * keeps the previous/plain rendering instead of blocking the UI thread.
     */
    fun analyze(source: String, isCancelled: () -> Boolean = { false }): As3SyntaxAnalysis? {
        if (source.length > MAX_HIGHLIGHT_CHARS) return null
        val spans = ArrayList<As3SyntaxSpan>(source.length / 24 + 16)
        var i = 0
        var lastCheck = 0
        var inMetadata = false
        var expectedIdentifier = ""

        fun emit(start: Int, end: Int, argb: Long, bold: Boolean) {
            if (end <= start) return
            val previous = spans.lastOrNull()
            if (previous != null && previous.end == start && previous.argb == argb && previous.bold == bold) {
                spans[spans.lastIndex] = previous.copy(end = end)
            } else {
                spans.add(As3SyntaxSpan(start, end, argb, bold))
            }
        }

        while (i < source.length) {
            if (i - lastCheck >= CANCELLATION_CHECK_INTERVAL) {
                if (isCancelled()) return null
                lastCheck = i
            }
            val start = i
            val c = source[i]
            if (c == '/' && source.getOrNull(i + 1) == '/') {
                var end = i + 2
                while (end < source.length && source[end] != '\n') end++
                emit(start, end, COLOR_COMMENT, false)
                i = end
            } else if (c == '/' && source.getOrNull(i + 1) == '*') {
                var end = i + 2
                while (end + 1 < source.length && !(source[end] == '*' && source[end + 1] == '/')) end++
                end = if (end + 1 < source.length) end + 2 else source.length
                emit(start, end, COLOR_COMMENT, false)
                i = end
            } else if (c == '\'' || c == '"') {
                val quote = c
                var end = i + 1
                var escaped = false
                while (end < source.length) {
                    val current = source[end++]
                    if (escaped) escaped = false
                    else if (current == '\\') escaped = true
                    else if (current == quote) break
                }
                emit(start, end, COLOR_STRING, false)
                i = end
            } else if (c.isDigit()) {
                var end = i + 1
                while (end < source.length) {
                    val current = source[end]
                    if (current.isLetterOrDigit() || current == '.' || current == '_') end++ else break
                }
                emit(start, end, COLOR_NUMBER, false)
                i = end
            } else if (isIdentifierStart(c)) {
                var end = i + 1
                while (end < source.length && isIdentifierPart(source[end])) end++
                val token = source.substring(i, end)
                var lookahead = end
                while (lookahead < source.length && source[lookahead].isWhitespace()) lookahead++
                val next = source.getOrNull(lookahead)
                val bold = token in KEYWORDS || expectedIdentifier.isNotBlank()
                val argb = when {
                    inMetadata || token in METADATA -> COLOR_METADATA
                    expectedIdentifier == "type" -> COLOR_TYPE
                    expectedIdentifier == "function" -> COLOR_FUNCTION
                    token in KEYWORDS -> COLOR_KEYWORD
                    token in TYPES -> COLOR_TYPE
                    token in CONSTANTS -> COLOR_CONSTANT
                    next == '(' -> COLOR_FUNCTION
                    else -> 0L
                }
                if (argb != 0L) emit(start, end, argb, bold)
                expectedIdentifier = when (token) {
                    "class", "interface", "extends", "implements", "new", "is", "as", "catch" -> "type"
                    "function" -> "function"
                    else -> ""
                }
                i = end
            } else {
                i++
                when (c) {
                    '[' -> inMetadata = startsMetadataAnnotation(source, start)
                    ']' -> inMetadata = false
                    ':' -> expectedIdentifier = "type"
                    else -> if (!c.isWhitespace() && c != '<' && c != ',' && c != '.') expectedIdentifier = ""
                }
            }
        }
        return As3SyntaxAnalysis(spans, countLines(source))
    }
}
