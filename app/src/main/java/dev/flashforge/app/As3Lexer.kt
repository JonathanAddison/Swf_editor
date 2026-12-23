package dev.flashforge.app

/**
 * AS3-aware lexer for the editor.
 *
 * It reports only tokens that need a colour, in document order, and never allocates a token
 * object. Plain identifiers, punctuation and whitespace produce no callback at all, which keeps
 * the number of text spans (and therefore Compose text-layout work) small. The classification is
 * identical to the previous in-line implementation, except that a quoted string now ends at the
 * end of its line when the closing quote is missing, so one stray apostrophe (for example in a
 * regular-expression literal) can no longer colour the rest of the file as a string.
 */
internal object As3Lexer {
    const val KIND_DEFAULT = 0
    const val KIND_COMMENT = 1
    const val KIND_STRING = 2
    const val KIND_NUMBER = 3
    const val KIND_KEYWORD = 4
    const val KIND_TYPE = 5
    const val KIND_CONSTANT = 6
    const val KIND_FUNCTION = 7
    const val KIND_METADATA = 8

    private const val EXPECT_NONE = 0
    private const val EXPECT_TYPE = 1
    private const val EXPECT_FUNCTION = 2

    fun interface TokenSink {
        fun onToken(start: Int, end: Int, kind: Int, bold: Boolean)
    }

    private val keywords = hashSetOf(
        "package", "import", "class", "interface", "extends", "implements", "function", "var", "const",
        "public", "private", "protected", "internal", "static", "override", "final", "dynamic", "native",
        "get", "set", "return", "if", "else", "switch", "case", "default", "for", "each", "while",
        "do", "break", "continue", "try", "catch", "finally", "throw", "new", "delete", "typeof", "is",
        "as", "in", "instanceof", "include", "use", "namespace", "with", "super", "this", "void",
        "arguments", "rest", "param", "prototype", "override", "CONFIG",
    )
    private val types = hashSetOf(
        "String", "Boolean", "int", "uint", "Number", "Object", "Array", "Vector", "XML", "XMLList",
        "Date", "Class", "RegExp", "Function", "ByteArray", "Error", "Namespace", "QName", "Dictionary",
        "MovieClip", "Sprite", "DisplayObject", "Event", "MouseEvent", "KeyboardEvent",
    )
    private val constants = hashSetOf("true", "false", "null", "undefined", "NaN", "Infinity")
    private val metadata = hashSetOf(
        "Bindable", "Embed", "Event", "DefaultProperty", "ArrayElementType", "RemoteClass", "Transient",
        "Inspectable", "SkinPart", "PostConstruct", "PreDestroy", "Inject", "Resource", "SWF",
    )

    private fun isIdentifierStart(c: Char) = c == '_' || c == '$' || c.isLetter()
    private fun isIdentifierPart(c: Char) = isIdentifierStart(c) || c.isDigit()

    fun scan(source: String, sink: TokenSink) {
        val length = source.length
        var i = 0
        var inMetadata = false
        var expected = EXPECT_NONE

        fun startsMetadataAnnotation(offset: Int): Boolean {
            var cursor = offset + 1
            while (cursor < length && source[cursor].isWhitespace()) cursor++
            if (cursor >= length || !isIdentifierStart(source[cursor])) return false
            val start = cursor++
            while (cursor < length && isIdentifierPart(source[cursor])) cursor++
            return source.substring(start, cursor) in metadata
        }

        while (i < length) {
            val start = i
            val c = source[i]
            if (c == '/' && i + 1 < length && source[i + 1] == '/') {
                var end = i + 2
                while (end < length && source[end] != '\n') end++
                sink.onToken(i, end, KIND_COMMENT, false)
                i = end
            } else if (c == '/' && i + 1 < length && source[i + 1] == '*') {
                var end = i + 2
                while (end + 1 < length && !(source[end] == '*' && source[end + 1] == '/')) end++
                end = if (end + 1 < length) end + 2 else length
                sink.onToken(i, end, KIND_COMMENT, false)
                i = end
            } else if (c == '\'' || c == '"') {
                var end = i + 1
                var escaped = false
                while (end < length) {
                    val current = source[end]
                    if (escaped) {
                        escaped = false
                        end++
                    } else if (current == '\n') {
                        break // unterminated string: stop at the end of the line
                    } else if (current == '\\') {
                        escaped = true
                        end++
                    } else {
                        end++
                        if (current == c) break
                    }
                }
                sink.onToken(i, end, KIND_STRING, false)
                i = end
            } else if (c.isDigit()) {
                var end = i + 1
                while (end < length) {
                    val current = source[end]
                    if (current.isLetterOrDigit() || current == '.' || current == '_') end++ else break
                }
                sink.onToken(i, end, KIND_NUMBER, false)
                i = end
            } else if (isIdentifierStart(c)) {
                var end = i + 1
                while (end < length && isIdentifierPart(source[end])) end++
                val token = source.substring(i, end)
                var lookahead = end
                while (lookahead < length && source[lookahead].isWhitespace()) lookahead++
                val nextIsParenthesis = lookahead < length && source[lookahead] == '('
                val kind = when {
                    inMetadata || token in metadata -> KIND_METADATA
                    expected == EXPECT_TYPE -> KIND_TYPE
                    expected == EXPECT_FUNCTION -> KIND_FUNCTION
                    token in keywords -> KIND_KEYWORD
                    token in types -> KIND_TYPE
                    token in constants -> KIND_CONSTANT
                    nextIsParenthesis -> KIND_FUNCTION
                    else -> KIND_DEFAULT
                }
                val bold = token in keywords || expected != EXPECT_NONE
                if (kind != KIND_DEFAULT || bold) sink.onToken(i, end, kind, bold)
                expected = when (token) {
                    "class", "interface", "extends", "implements", "new", "is", "as", "catch" -> EXPECT_TYPE
                    "function" -> EXPECT_FUNCTION
                    else -> EXPECT_NONE
                }
                i = end
            } else {
                i++
                when (c) {
                    '[' -> inMetadata = startsMetadataAnnotation(start)
                    ']' -> inMetadata = false
                    ':' -> expected = EXPECT_TYPE
                    else -> if (!c.isWhitespace()) {
                        if (c != '<' && c != ',' && c != '.') expected = EXPECT_NONE
                    }
                }
            }
        }
    }
}
