package dev.flashforge.app

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class As3SearchTextTest {
    @Test
    fun countsEveryMatchAndBuildsContextPreviews() {
        val text = "alpha\nFoo bar\nbeta foo\ngamma"
        val summary = As3TextOps.searchText(text, "foo", caseSensitive = false, maxPreviews = 6)
        assertEquals(2, summary.count)
        assertEquals(listOf(2, 3), summary.previews.map { it.line })
        assertEquals("  1: alpha\n› 2: Foo bar\n  3: beta foo", summary.previews[0].text)
        assertEquals("  2: Foo bar\n› 3: beta foo\n  4: gamma", summary.previews[1].text)
    }

    @Test
    fun caseSensitiveSearchOnlyMatchesExactCase() {
        val summary = As3TextOps.searchText("Foo\nfoo\nFOO", "foo", caseSensitive = true, maxPreviews = 6)
        assertEquals(1, summary.count)
        assertEquals(2, summary.previews.single().line)
    }

    @Test
    fun limitsPreviewsButStillCountsEveryMatch() {
        val text = (1..20).joinToString("\n") { "line $it needle" }
        val summary = As3TextOps.searchText(text, "needle", caseSensitive = true, maxPreviews = 6)
        assertEquals(20, summary.count)
        assertEquals(6, summary.previews.size)
        assertEquals(1, summary.previews.first().line)
        assertEquals(6, summary.previews.last().line)
    }

    @Test
    fun severalMatchesOnOneLineProduceOnePreview() {
        val summary = As3TextOps.searchText("foo foo foo\nbar", "foo", caseSensitive = true, maxPreviews = 6)
        assertEquals(3, summary.count)
        assertEquals(1, summary.previews.size)
    }

    @Test
    fun emptyQueryAndMissingMatchProduceNothing() {
        assertEquals(0, As3TextOps.searchText("abc", "", caseSensitive = true, maxPreviews = 6).count)
        val none = As3TextOps.searchText("abc", "zzz", caseSensitive = true, maxPreviews = 6)
        assertEquals(0, none.count)
        assertTrue(none.previews.isEmpty())
    }

    @Test
    fun firstLastAndTrailingNewlineLinesKeepTheOriginalContextRules() {
        assertEquals("› 1: foo", As3TextOps.searchText("foo", "foo", true, 6).previews.single().text)
        // text ending in a line feed has a final, empty line that is shown as context
        assertEquals(
            "  1: x\n› 2: foo\n  3: ",
            As3TextOps.searchText("x\nfoo\n", "foo", true, 6).previews.single().text,
        )
        // carriage returns are preserved exactly like the previous line-splitting implementation
        assertEquals(
            "  1: a\r\n› 2: foo\r\n  3: ",
            As3TextOps.searchText("a\r\nfoo\r\n", "foo", true, 6).previews.single().text,
        )
    }

    @Test
    fun longLinesAreTrimmedAroundTheMatch() {
        val line = "x".repeat(300) + "needle" + "y".repeat(300)
        val preview = As3TextOps.searchText(line, "needle", true, 6).previews.single().text
        assertTrue(preview.startsWith("› 1: …"))
        assertTrue(preview.endsWith("…"))
        assertTrue(preview.contains("needle"))
        assertTrue(preview.length < 260)
    }

    @Test
    fun matchLimitStopsEarlyWithoutChangingOrder() {
        val text = "a a a a a a a a"
        val limited = As3TextOps.findMatches(text, "a", caseSensitive = true, limit = 3)
        assertEquals(listOf(0, 2, 4), limited.map { it.start })
        assertEquals(8, As3TextOps.findMatches(text, "a", caseSensitive = true).size)
        assertEquals(8, As3TextOps.countMatches(text, "a", caseSensitive = true))
    }

    @Test
    fun lineHelpersMatchEditorExpectations() {
        assertEquals(1, As3TextOps.countLines(""))
        assertEquals(3, As3TextOps.countLines("a\nb\n"))
        assertArrayEquals(intArrayOf(0), As3TextOps.lineStarts(""))
        assertArrayEquals(intArrayOf(0, 2, 4), As3TextOps.lineStarts("a\nb\n"))
    }

    @Test
    fun replaceAllCountedReplacesEveryOccurrence() {
        val (updated, count) = As3TextOps.replaceAllCounted("Foo foo FOO", "foo", "bar", caseSensitive = false)
        assertEquals("bar bar bar", updated)
        assertEquals(3, count)
        assertEquals("Foo bar FOO", As3TextOps.replaceAllCounted("Foo foo FOO", "foo", "bar", caseSensitive = true).first)
    }
}
