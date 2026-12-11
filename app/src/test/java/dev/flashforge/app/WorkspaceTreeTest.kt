package dev.flashforge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WorkspaceTreeTest {
    @Test
    fun searchHitsAreGroupedIntoNestedDirectories() {
        val hits = listOf(
            SearchHit("scripts/com/example/App.as", "App.as", 2, listOf(CodePreview(4, "› 4: class App"))),
            SearchHit("scripts/com/example/model/User.as", "User.as", 1, emptyList()),
            SearchHit("scripts/utils/Strings.as", "Strings.as", 3, emptyList()),
        )

        val tree = buildSearchTree(hits)
        assertEquals(1, tree.size)
        assertEquals("scripts", tree[0].name)
        assertTrue(tree[0].isDirectory)

        val example = tree[0].children.first { it.name == "com" }.children.first { it.name == "example" }
        assertEquals(setOf("App.as", "model"), example.children.map { it.name }.toSet())
        val app = example.children.first { it.name == "App.as" }
        assertNotNull(app.hit)
        assertEquals("scripts/com/example/App.as", app.hit?.path)
    }

    @Test
    fun expandedFolderPathsAreRetainedAcrossVisibleTreeRebuilds() {
        val tree = TreeNode(
            "scripts", "scripts", true, children = listOf(
                TreeNode("com", "scripts/com", true, children = listOf(
                    TreeNode("Screen.as", "scripts/com/Screen.as", false),
                )),
            ),
        )
        val expanded = setOf("scripts", "scripts/com")
        val rows = visibleTreeRows(listOf(tree), expanded)
        assertEquals(listOf("scripts", "scripts/com", "scripts/com/Screen.as"), rows.map { it.node.path })
    }

    @Test
    fun aNewSearchExpandsEveryAncestorOfMatchingFiles() {
        val hits = listOf(
            SearchHit("scripts/com/app/Main.as", "Main.as", 1, emptyList()),
            SearchHit("scripts/utils/Net.as", "Net.as", 1, emptyList()),
        )
        assertEquals(setOf("scripts", "scripts/com", "scripts/com/app", "scripts/utils"), searchDirectoryPaths(hits))
    }

    @Test
    fun fileHitPathIsKeptForEditorNavigation() {
        val hit = SearchHit("scripts/pkg/Screen.as", "Screen.as", 1, emptyList())
        val file = buildSearchTree(listOf(hit)).single().children.single().children.single()
        assertTrue(!file.isDirectory)
        assertEquals(hit.path, file.hit?.path)
    }
}
