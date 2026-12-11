package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Test

class As3TextOpsTest {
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
