package dev.flashforge.app

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.OffsetMapping
import androidx.compose.ui.text.input.TransformedText
import androidx.compose.ui.text.input.VisualTransformation

/** Above this size Compose text layout, not the lexer, dominates; the editor switches colours off. */
internal const val SYNTAX_HIGHLIGHT_MAX_CHARS = 60_000

/**
 * AS3 colouring for the editor. It preserves a strict 1:1 offset mapping.
 *
 * Compose calls [filter] for every change of the TextFieldValue, including pure cursor and
 * selection moves, so the last result is cached by text content. The text is appended once and
 * coloured through shared [SpanStyle] instances; plain identifiers get no span at all.
 */
internal class As3SyntaxVisualTransformation : VisualTransformation {
    private var cachedSource: String? = null
    private var cachedResult: TransformedText? = null

    override fun filter(text: AnnotatedString): TransformedText {
        val source = text.text
        val previousSource = cachedSource
        val previous = cachedResult
        if (previous != null && previousSource != null && (previousSource === source || previousSource == source)) {
            return previous
        }
        if (source.length > SYNTAX_HIGHLIGHT_MAX_CHARS) return TransformedText(text, OffsetMapping.Identity)
        val result = TransformedText(
            buildAnnotatedString {
                append(source)
                As3Lexer.scan(source) { start, end, kind, bold -> addStyle(styleFor(kind, bold), start, end) }
            },
            OffsetMapping.Identity,
        )
        cachedSource = source
        cachedResult = result
        return result
    }

    private companion object {
        private fun colorOf(kind: Int): Color = when (kind) {
            As3Lexer.KIND_COMMENT -> Color(0xFF86A2BC)
            As3Lexer.KIND_STRING -> Color(0xFFC8F28B)
            As3Lexer.KIND_NUMBER -> Color(0xFFFFC66D)
            As3Lexer.KIND_KEYWORD -> Color(0xFFD7AEFF)
            As3Lexer.KIND_TYPE -> Color(0xFF75E6F3)
            As3Lexer.KIND_CONSTANT -> Color(0xFFFF9BC9)
            As3Lexer.KIND_FUNCTION -> Color(0xFF8CCBFF)
            As3Lexer.KIND_METADATA -> Color(0xFFFFD27A)
            else -> Color(0xFFDDE8F7)
        }

        // One immutable style per (kind, bold) pair; index = kind * 2 + bold.
        private val styles: Array<SpanStyle> = Array(18) { index ->
            SpanStyle(
                color = colorOf(index / 2),
                fontWeight = if (index % 2 == 1) FontWeight.Bold else FontWeight.Normal,
            )
        }

        fun styleFor(kind: Int, bold: Boolean): SpanStyle = styles[kind * 2 + (if (bold) 1 else 0)]
    }
}
