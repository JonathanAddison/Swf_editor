package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Test

class As3TextOpsTest {
    @Test
    fun countMatchesUsesNonOverlappingUtf16Ranges() {
        assertEquals(2, As3TextOps.countMatches("aaaa", "aa", true))
        assertEquals(1, As3TextOps.countMatches("aaa", "aa", true))
        assertEquals(0, As3TextOps.countMatches("abc", "", true))
        assertEquals(2, As3TextOps.countMatchesInRange("xAbcABCz", "abc", false, 1, 7))
        assertEquals(1, As3TextOps.countMatchesInRange("xAbcABCz", "Abc", true, 1, 5))
    }

    @Test
    fun primitiveMatchOffsetsAndReplacementPreserveEditorPositions() {
        val source = "foo Foo foo"
        val starts = As3TextOps.findMatchStarts(source, "foo", false)
        assertEquals(listOf(0, 4, 8), starts.toList())
        assertEquals("x x x", As3TextOps.replaceAllFromOffsets(source, starts, 3, "x"))
        assertEquals("x Foo x" to 2, As3TextOps.replaceAllCounted(source, "foo", "x", true))
    }

    @Test
    fun semanticFingerprintIgnoresWhitespaceAndComments() {
        val first = """package demo { /* comment */ public function run():void { trace("hello world"); } }"""
        val second = """package demo{public function run():void{trace("hello world");}}"""
        assertEquals(As3TextOps.semanticFingerprint(first), As3TextOps.semanticFingerprint(second))
    }

    @Test
    fun semanticFingerprintPreservesStringsAndOperators() {
        assertNotEquals(
            As3TextOps.semanticFingerprint("var value:String = \"a b\"; value += 1;"),
            As3TextOps.semanticFingerprint("var value:String = \"ab\"; value += 1;"),
        )
        assertNotEquals(
            As3TextOps.semanticFingerprint("var n:int = a + +b;"),
            As3TextOps.semanticFingerprint("var n:int = a++ + b;"),
        )
    }
}
