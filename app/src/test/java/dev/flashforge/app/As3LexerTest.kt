package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class As3LexerTest {
    private data class Token(val text: String, val kind: Int, val bold: Boolean)

    private fun tokens(source: String): List<Token> {
        val out = ArrayList<Token>()
        As3Lexer.scan(source) { start, end, kind, bold -> out += Token(source.substring(start, end), kind, bold) }
        return out
    }

    private fun kinds(source: String) = tokens(source).map { it.text to it.kind }

    @Test
    fun colorsKeywordsTypesFunctionsNumbersAndStrings() {
        val source = "public class Main extends Sprite { var x:int = 5; function run():void { trace(\"hi\"); } }"
        assertEquals(
            listOf(
                "public" to As3Lexer.KIND_KEYWORD,
                "class" to As3Lexer.KIND_KEYWORD,
                "Main" to As3Lexer.KIND_TYPE,
                "extends" to As3Lexer.KIND_KEYWORD,
                "Sprite" to As3Lexer.KIND_TYPE,
                "var" to As3Lexer.KIND_KEYWORD,
                "int" to As3Lexer.KIND_TYPE,
                "5" to As3Lexer.KIND_NUMBER,
                "function" to As3Lexer.KIND_KEYWORD,
                "run" to As3Lexer.KIND_FUNCTION,
                "void" to As3Lexer.KIND_TYPE,
                "trace" to As3Lexer.KIND_FUNCTION,
                "\"hi\"" to As3Lexer.KIND_STRING,
            ),
            kinds(source),
        )
    }

    @Test
    fun keywordsAndDeclaredNamesAreBoldButCallsAreNot() {
        val byText = tokens("class Main { trace(1); }").associateBy { it.text }
        assertTrue(byText.getValue("class").bold)
        assertTrue(byText.getValue("Main").bold)
        assertTrue(!byText.getValue("trace").bold)
    }

    @Test
    fun plainIdentifiersAndPunctuationProduceNoTokens() {
        assertTrue(tokens("foo bar_baz \$qux ; , ( ) { }").isEmpty())
    }

    @Test
    fun commentsRunToTheEndOfTheLineOrTheClosingMarker() {
        val source = "a // line comment\nb /* block\ncomment */ c /* unterminated"
        assertEquals(
            listOf(
                "// line comment" to As3Lexer.KIND_COMMENT,
                "/* block\ncomment */" to As3Lexer.KIND_COMMENT,
                "/* unterminated" to As3Lexer.KIND_COMMENT,
            ),
            kinds(source),
        )
    }

    @Test
    fun escapedQuotesStayInsideTheString() {
        val source = "var s = 'it\\'s' + \"say \\\"x\\\"\";"
        val strings = tokens(source).filter { it.kind == As3Lexer.KIND_STRING }.map { it.text }
        assertEquals(listOf("'it\\'s'", "\"say \\\"x\\\"\""), strings)
    }

    @Test
    fun anUnterminatedQuoteEndsAtTheEndOfItsLine() {
        val source = "var a = it's;\nvar b = 2;"
        val all = kinds(source)
        assertEquals("'s;" to As3Lexer.KIND_STRING, all.first { it.second == As3Lexer.KIND_STRING })
        // the second line is still lexed normally
        assertEquals(2, all.count { it == "var" to As3Lexer.KIND_KEYWORD })
        assertTrue(all.contains("2" to As3Lexer.KIND_NUMBER))
    }

    @Test
    fun metadataAnnotationsAreRecognised() {
        val all = kinds("[Bindable]\npublic var x:int;")
        assertEquals("Bindable" to As3Lexer.KIND_METADATA, all.first())
    }

    @Test
    fun arrayAccessIsNotMetadata() {
        // "[ i ]" after an identifier that is not a known annotation must not colour its contents
        assertTrue(tokens("a[idx]").isEmpty())
    }

    @Test
    fun largeInputIsScannedInOnePass() {
        val source = "var value:int = 1; // c\n".repeat(20_000)
        var count = 0
        As3Lexer.scan(source) { _, _, _, _ -> count++ }
        assertEquals(20_000 * 4, count) // per line: var, int, 1 and the comment (plain names emit nothing)
    }
}
