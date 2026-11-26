package com.mountaya.flutter.elements

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/** Reads the credit of TileJSON texts on the JVM, as the request hook reads an answer's body. */
internal class TileJsonTest {
    @Test
    fun aTileJsonNamingItsVersionAnswersItsCredit() {
        assertEquals(
            "<a href=\"https://www.openstreetmap.org/copyright\">© OpenStreetMap</a>",
            tileJsonAttribution(
                """
                {"tilejson": "3.0.0", "tiles": ["https://tiles.example.test/{z}/{x}/{y}.pbf"],
                 "vector_layers": [{"id": "roads", "fields": {"name": "String"}}], "minzoom": 0, "maxzoom": 14.5,
                 "bounds": [-180, -85.05, 180, 85.05], "scheme": null, "fillzoom": false,
                 "attribution": "<a href=\"https://www.openstreetmap.org/copyright\">© OpenStreetMap</a>"}
                """.trimIndent(),
            ),
        )
    }

    @Test
    fun aDocumentNamingNoVersionOrNoCreditAnswersNone() {
        assertNull(tileJsonAttribution("""{"attribution": "© Somebody"}"""), "no `tilejson`: no TileJSON")
        assertNull(tileJsonAttribution("""{"tilejson": "3.0.0"}"""))
        assertNull(tileJsonAttribution("""{"tilejson": "3.0.0", "attribution": ""}"""), "an empty credit is none")
        assertNull(tileJsonAttribution("""{"tilejson": "3.0.0", "attribution": 3}"""))
        assertNull(
            tileJsonAttribution("""{"tilejson": "3.0.0", "attribution": "© One", "attribution": null}"""),
            "a later member of one name stands over an earlier one",
        )
        assertNull(
            tileJsonAttribution("""{"tilejson": "3.0.0", "extra": {"attribution": "© Nested"}}"""),
            "a member nested in another is passed over",
        )
    }

    @Test
    fun aTextJsonDoesNotWriteIsNoTileJson() {
        for (text in listOf(
            "",
            "[]",
            "\"tilejson\"",
            """{"tilejson": "3.0.0", "attribution": "© One"""",
            """{"tilejson": "3.0.0", "attribution": "© One"} trailing""",
            """{"tilejson": 3.0.0.1, "attribution": "© One"}""",
            """{"tilejson": "3.0.0" "attribution": "© One"}""",
            """{'tilejson': '3.0.0', 'attribution': '© One'}""",
            """{"tilejson": "3.0.0", "attribution": "© \x One"}""",
            "{\"tilejson\": \"3.0.0\", \"attribution\": \"©\nOne\"}",
            "{\"tilejson\": " + "[".repeat(100) + "]".repeat(100) + ", \"attribution\": \"© One\"}",
        )) {
            assertNull(tileJsonAttribution(text), text)
        }
    }

    @Test
    fun anEscapeIsReadAsTheCharacterItWrites() {
        assertEquals(
            "Imagery \"Sat\" \\ © / tab\t",
            tileJsonAttribution("""{"attribution":"Imagery \"Sat\" \\ © \/ tab\t","tilejson":"2.2.0"}"""),
        )
    }
}
