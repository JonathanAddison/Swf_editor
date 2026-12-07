package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Test

class As3TextOpsTest {
    @Test
    fun findsLiteralMatchesIgnoringCase() {
        val matches = As3TextOps.findMatches("License license LICENSE", "license", false)
        assertEquals(listOf(As3TextMatch(0, 7), As3TextMatch(8, 15), As3TextMatch(16, 23)), matches)
    }

    @Test
    fun searchTreatsMetacharactersAsLiteralText() {
        assertEquals(
            listOf(As3TextMatch(2, 5)),
            As3TextOps.findMatches("x a.b y", "a.b", true),
        )
    }

    @Test
    fun replaceAllTreatsDollarAndBackslashAsLiteralCharacters() {
        val source = "license LICENSE"
        val matches = As3TextOps.findMatches(source, "license", false)
        assertEquals("$1\\literal $1\\literal", As3TextOps.replaceAll(source, matches, "$1\\literal"))
    }

    @Test
    fun emptyReplacementDeletesEveryMatch() {
        val source = "remove me remove me"
        val matches = As3TextOps.findMatches(source, "remove ", true)
        assertEquals("me me", As3TextOps.replaceAll(source, matches, ""))
    }

    @Test
    fun replaceOneRejectsAnOutOfRangeMatch() {
        try {
            As3TextOps.replaceOne("abc", As3TextMatch(2, 8), "x")
            throw AssertionError("Expected invalid range to be rejected")
        } catch (_: IllegalArgumentException) {
            // Expected.
        }
    }
}
