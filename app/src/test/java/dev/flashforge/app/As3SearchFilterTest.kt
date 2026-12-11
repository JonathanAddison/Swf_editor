package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class As3SearchFilterTest {
    private val sample = listOf(
        "package com.game {",
        "    public class Main {",
        "        trace(\"start\");",
        "        var sprite:Sprite = new Sprite();",
        "        trace(sprite.name);",
        "        // trace disabled",
        "    }",
        "}",
    ).joinToString("\n")

    @Test
    fun lineStartsHandlesTrailingNewlineAndCrlf() {
        assertEquals(listOf(0), As3TextOps.lineStarts("").toList())
        assertEquals(listOf(0, 2), As3TextOps.lineStarts("a\n").toList())
        assertEquals(listOf(0, 4, 8), As3TextOps.lineStarts("ab\r\ncd\r\n").toList())
        val starts = As3TextOps.lineStarts("ab\r\ncd")
        assertEquals(2, As3TextOps.lineEnd("ab\r\ncd", starts, 0))
        assertEquals(6, As3TextOps.lineEnd("ab\r\ncd", starts, 1))
    }

    @Test
    fun countMatchesInRespectsRangeAndCase() {
        val text = "abcABCabc"
        assertEquals(3, As3TextOps.countMatchesIn(text, "abc", false, 0, text.length))
        assertEquals(2, As3TextOps.countMatchesIn(text, "abc", true, 0, text.length))
        assertEquals(1, As3TextOps.countMatchesIn(text, "abc", true, 3, text.length))
        assertEquals(0, As3TextOps.countMatchesIn(text, "abcd", false, 0, text.length))
        assertEquals(As3TextOps.findMatches(text, "abc", false).size, As3TextOps.countMatches(text, "abc", false))
    }

    @Test
    fun filterKeepsOnlyLinesContainingQueryAndFilter() {
        val result = As3TextOps.filterResultLines(sample, "scripts/com/game/Main.as", "trace", "sprite", false)
        assertEquals(1, result.count)
        assertEquals(listOf(4), result.lines)
    }

    @Test
    fun filterOnPathKeepsWholeFile() {
        val result = As3TextOps.filterResultLines(sample, "scripts/com/game/Main.as", "trace", "Main", false)
        assertEquals(3, result.count)
        assertEquals(listOf(2, 4, 5), result.lines)
    }

    @Test
    fun filterIsCaseSensitiveWhenRequested() {
        val result = As3TextOps.filterResultLines(sample, "scripts/com/game/Main.as", "trace", "Sprite", true)
        assertEquals(0, result.count)
        assertTrue(result.lines.isEmpty())
    }

    @Test
    fun emptyFilterKeepsAllQueryLines() {
        val result = As3TextOps.filterResultLines(sample, "scripts/com/game/Main.as", "trace", "", false)
        assertEquals(3, result.count)
        assertEquals(listOf(2, 4, 5), result.lines)
    }

    @Test
    fun filteredReplaceOnlyTouchesKeptLines() {
        val (updated, count) = As3TextOps.replaceAllFiltered(sample, "scripts/com/game/Main.as", "trace", "sprite", "log", false)
        assertEquals(1, count)
        assertTrue(updated.contains("log(sprite.name);"))
        assertTrue(updated.contains("trace(\"start\");"))
        assertTrue(updated.contains("// trace disabled"))
    }

    @Test
    fun filteredReplaceCountEqualsPreviewCount() {
        val preview = As3TextOps.filterResultLines(sample, "scripts/com/game/Main.as", "trace", "sprite", false)
        val (_, count) = As3TextOps.replaceAllFiltered(sample, "scripts/com/game/Main.as", "trace", "sprite", "log", false)
        assertEquals(preview.count, count)
    }

    @Test
    fun unfilteredReplaceEqualsClassicReplaceAll() {
        val classic = As3TextOps.replaceAllCounted(sample, "trace", "log", false)
        val viaFiltered = As3TextOps.replaceAllFiltered(sample, "scripts/com/game/Main.as", "trace", null, "log", false)
        assertEquals(classic, viaFiltered)
        val emptyFilter = As3TextOps.replaceAllFiltered(sample, "scripts/com/game/Main.as", "trace", "", "log", false)
        assertEquals(classic, emptyFilter)
    }

    @Test
    fun replacementContainingQueryIsSafe() {
        val (updated, count) = As3TextOps.replaceAllFiltered("ab\nab", "scripts/A.as", "a", "b", "aa", false)
        assertEquals("aab\naab", updated)
        assertEquals(2, count)
    }

    @Test
    fun crlfLinesAreHandled() {
        val text = "trace(x);\r\ntrace(y);\r\n"
        val preview = As3TextOps.filterResultLines(text, "scripts/A.as", "trace", "y", false)
        assertEquals(1, preview.count)
        assertEquals(listOf(1), preview.lines)
        val (updated, count) = As3TextOps.replaceAllFiltered(text, "scripts/A.as", "trace", "y", "log", false)
        assertEquals("trace(x);\r\nlog(y);\r\n", updated)
        assertEquals(1, count)
    }

    @Test
    fun lexerSpansAreSortedAndInsideBounds() {
        val source = "package com { class A extends B { function f():void { trace(\"hi\"); } } } // tail"
        val analysis = As3SyntaxLexer.analyze(source)!!
        assertTrue(analysis.spans.isNotEmpty())
        var last = 0
        for (span in analysis.spans) {
            assertTrue(span.start >= last)
            assertTrue(span.end > span.start)
            assertTrue(span.end <= source.length)
            last = span.end
        }
        val packageSpan = analysis.spans.first()
        assertEquals(0, packageSpan.start)
        assertEquals(7, packageSpan.end)
        assertEquals(As3SyntaxLexer.COLOR_KEYWORD, packageSpan.argb)
    }

    @Test
    fun lexerLineCountMatchesLines() {
        val source = "/* block\ncomment */\nvar s:String = \"a\nb\";\n// end"
        val analysis = As3SyntaxLexer.analyze(source)!!
        assertEquals(source.lines().size, analysis.lineCount)
        assertEquals(analysis.lineCount, As3SyntaxLexer.countLines(source))
    }

    @Test
    fun lexerGuardsLargeDocuments() {
        assertNull(As3SyntaxLexer.analyze("x".repeat(As3SyntaxLexer.MAX_HIGHLIGHT_CHARS + 1)))
    }

    @Test
    fun lexerHonorsCancellation() {
        val source = "var x:int = 1;\n".repeat(3000)
        assertNull(As3SyntaxLexer.analyze(source) { true })
        assertTrue(As3SyntaxLexer.analyze(source) { false }!!.spans.isNotEmpty())
    }
}
