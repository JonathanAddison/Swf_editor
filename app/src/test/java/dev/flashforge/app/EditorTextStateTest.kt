package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Test

class EditorTextStateTest {
    @Test
    fun editorTextCanBeUpdatedWithoutReplacingItsStateHolder() {
        val state = EditorTextState("initial")
        state.update("updated")
        assertEquals("updated", state.text)
    }
}
