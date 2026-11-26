package com.mountaya.flutter.elements

import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Protocol
import okhttp3.Request
import okhttp3.Response
import okhttp3.ResponseBody.Companion.toResponseBody
import java.io.BufferedReader
import java.io.IOException
import java.io.InputStreamReader
import java.net.ServerSocket
import java.net.Socket
import java.util.Collections
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertSame
import kotlin.test.assertTrue

/**
 * Sends requests through the hook's two interceptors on the JVM, with no MapLibre: the last interceptor
 * of each client stands for the server, answering what a test states and recording the headers each
 * request reached it with, and a loopback server stands for two hosts where a redirect must cross the
 * network. MapLibre's slot is a recorder here, since MapLibre loads on a device alone.
 */
internal class MapRequestHookTest {
    private var wakes = 0
    private val listener = MapRequestHook.Listener { wakes += 1 }
    private var otherWakes = 0
    private val other = MapRequestHook.Listener { otherWakes += 1 }
    private val reached = mutableListOf<Request>()

    /** Every client the hook handed MapLibre's slot, null for MapLibre's own default, in order. */
    private val slotted = mutableListOf<OkHttpClient?>()

    @BeforeTest
    fun bind() {
        MapRequestHook.slot = { slotted.add(it) }
        MapRequestHook.base = null
    }

    @AfterTest
    fun release() {
        MapRequestHook.matched = {}
        MapRequestHook.releaseAll(listener)
        MapRequestHook.releaseAll(other)
        MapRequestHook.base = null
    }

    /** A client whose server answers [status] to every request, or fails it with [failure]. */
    private fun client(
        status: Int = 200,
        failure: ((Interceptor.Chain) -> Nothing)? = null,
    ): OkHttpClient =
        OkHttpClient
            .Builder()
            .addInterceptor(MapRequestHook.answers)
            .addInterceptor(MapRequestHook.headers)
            .addInterceptor { chain ->
                reached.add(chain.request())
                failure?.invoke(chain)
                Response
                    .Builder()
                    .request(chain.request())
                    .protocol(Protocol.HTTP_1_1)
                    .code(status)
                    .message("status $status")
                    .body("".toResponseBody(null))
                    .build()
            }.build()

    private fun send(
        client: OkHttpClient,
        url: String,
    ) = client.newCall(Request.Builder().url(url).build()).execute().close()

    /** A client whose server answers 200 with [body] of [type] to every request. */
    private fun answering(
        body: String,
        type: String?,
    ): OkHttpClient =
        OkHttpClient
            .Builder()
            .addInterceptor(MapRequestHook.answers)
            .addInterceptor(MapRequestHook.headers)
            .addInterceptor { chain ->
                reached.add(chain.request())
                Response
                    .Builder()
                    .request(chain.request())
                    .protocol(Protocol.HTTP_1_1)
                    .code(200)
                    .message("OK")
                    .apply { if (type != null) header("Content-Type", type) }
                    .body(body.toResponseBody(null))
                    .build()
            }.build()

    private fun rule(
        pattern: String,
        vararg headers: Pair<String, String>,
    ) = MapRequestHook.Rule(pattern, mapOf(*headers))

    @Test
    fun anAnswerIsMatchedOutsideTheLockAndHandedToTheEnginesOfTheMapsHoldingTheHookThen() {
        val tiles = "^https://tiles\\.example\\.test/"
        MapRequestHook.attach(listener, 1, 1, emptyList(), listOf(tiles))
        MapRequestHook.attach(other, 2, 1, emptyList(), listOf("^https://other\\.example\\.test/"))
        val client = client()

        // While the patterns are matched, another thread takes the lock at once: matching holds none.
        var tookLock = false
        MapRequestHook.matched = {
            val draining = thread { MapRequestHook.drain(other) }
            draining.join(TimeUnit.SECONDS.toMillis(2))
            tookLock = !draining.isAlive
        }
        send(client, "https://tiles.example.test/v1/a.pbf")
        assertTrue(tookLock, "the lock was free while the answer's patterns were matched")
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/v1/a.pbf", 200)), MapRequestHook.drain(listener))

        // The engine's one map lets go and another engine's map asks to hear the address between the
        // match and the handing on: the answer goes to the maps holding the hook as it is handed on.
        MapRequestHook.matched = {
            MapRequestHook.matched = {}
            MapRequestHook.release(listener, 1)
            MapRequestHook.attach(other, 3, 1, emptyList(), listOf(tiles))
        }
        send(client, "https://tiles.example.test/v1/b.pbf")
        assertEquals(emptyList(), MapRequestHook.drain(listener))
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/v1/b.pbf", 200)), MapRequestHook.drain(other))

        // With nothing between, the match made outside the lock is the one handed on.
        send(client, "https://tiles.example.test/v1/c.pbf")
        send(client, "https://elsewhere.example.test/v1/d.pbf")
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/v1/c.pbf", 200)), MapRequestHook.drain(other))
    }

    @Test
    fun aRequestARuleBlocksIsNeverSentAndIsHeardAsReachingNoAnswer() {
        val origin = "^https://tiles\\.example\\.test(?:[/?#]|$)"
        MapRequestHook.attach(
            listener,
            3,
            9,
            listOf(
                MapRequestHook.Rule(origin, mapOf("Accept-Language" to "fr"), blocks = true),
                rule("^https://tiles\\.example\\.test/", "X-Trace" to "app"),
            ),
            emptyList(),
        )
        val client = client()
        val failure =
            assertFailsWith<IOException> {
                send(client, "https://tiles.example.test/v1/tiles/zones/1/2/3.pbf")
            }
        assertNotNull(failure.message)
        assertTrue(reached.isEmpty(), "a blocked request reaches no server")
        assertEquals(
            listOf(MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/3.pbf", null, map = 3, credential = 9)),
            MapRequestHook.drain(listener),
        )

        // An address the blocking rule does not find is sent as ever.
        send(client, "https://fonts.example.test/0-255.pbf")
        assertEquals(1, reached.size)

        // The rules no longer block: the request is sent with its headers.
        MapRequestHook.attach(listener, 3, 10, listOf(rule(origin, "X-API-Key" to "pk_test_abc")), emptyList())
        send(client, "https://tiles.example.test/v1/tiles/zones/1/2/4.pbf")
        assertEquals("pk_test_abc", reached.last().header("X-API-Key"))
    }

    @Test
    fun aTileJsonsCreditIsHeardByEveryEngineWhateverItsMapsAskedToHear() {
        MapRequestHook.attach(listener, 1, 1, emptyList(), listOf("^https://tiles\\.example\\.test/zones/"))
        MapRequestHook.attach(other, 2, 1, emptyList(), emptyList())
        val tileJson = "{\"tilejson\":\"3.0.0\",\"attribution\":\"© OpenStreetMap contributors\"}"
        send(answering(tileJson, "application/json; charset=utf-8"), "https://tiles.example.test/sources/osm.json")
        // A body that opens with `{` is read whatever type it names.
        send(answering(tileJson, null), "https://tiles.example.test/sources/osm-untyped.json")
        // A body that names no TileJSON version, and one that is no JSON, credit nobody.
        send(answering("{\"attribution\":\"© Nobody\"}", "application/json"), "https://tiles.example.test/zones/style.json")
        send(answering("not json", "text/plain"), "https://tiles.example.test/sources/plain.txt")
        val credited =
            listOf(
                MapRequestHook.Answer(
                    "https://tiles.example.test/sources/osm.json",
                    200,
                    attribution = "© OpenStreetMap contributors",
                ),
                MapRequestHook.Answer(
                    "https://tiles.example.test/sources/osm-untyped.json",
                    200,
                    attribution = "© OpenStreetMap contributors",
                ),
            )
        assertEquals(credited + MapRequestHook.Answer("https://tiles.example.test/zones/style.json", 200), MapRequestHook.drain(listener))
        assertEquals(credited, MapRequestHook.drain(other))
    }

    @Test
    fun aRuleGivesItsHeadersWhereItsPatternFindsTheAddress() {
        MapRequestHook.attach(
            listener,
            1,
            1,
            listOf(
                rule("^https://tiles\\.example\\.test(?:[/?#]|$)", "X-API-Key" to "pk_test_abc", "Accept-Language" to "fr"),
                rule("^https://tiles\\.example\\.test/", "Accept-Language" to "de", "X-Trace" to "on"),
                rule("[unread", "X-Never" to "sent"),
            ),
            emptyList(),
        )
        val client = client()
        send(client, "https://tiles.example.test/v1/tiles/1/2/3.pbf")
        send(client, "https://fonts.example.test/tiles.example.test/0-255.pbf")
        send(client, "https://tiles.example.test.elsewhere.test/1/2/3.pbf")

        val tile = reached[0]
        assertEquals("pk_test_abc", tile.header("X-API-Key"))
        assertEquals("de", tile.header("Accept-Language"), "a later rule's header stands over an earlier one's")
        assertEquals("on", tile.header("X-Trace"))
        assertNull(tile.header("X-Never"), "a pattern the platform cannot read finds no address")
        for (elsewhere in reached.drop(1)) {
            assertNull(elsewhere.header("X-API-Key"), "no rule finds ${elsewhere.url}")
        }
    }

    @Test
    fun aHeaderNoRequestCarriesIsLeftOff() {
        MapRequestHook.attach(listener, 1, 1, listOf(rule("tiles", "X-Broken" to "a\nb", "X-API-Key" to "pk_test_abc")), emptyList())
        send(client(), "https://tiles.example.test/1/2/3.pbf")
        assertNull(reached.single().header("X-Broken"))
        assertEquals("pk_test_abc", reached.single().header("X-API-Key"))
    }

    @Test
    fun theMapThatHeldTheHookLastAmongThoseWhoseRulesFindTheAddressGivesItsHeadersAlone() {
        val origin = "^https://tiles\\.example\\.test(?:[/?#]|$)"
        MapRequestHook.attach(
            listener,
            1,
            1,
            listOf(
                rule(origin, "X-Share-Token" to "share_first", "Cookie" to "visitor=1"),
                rule("^https://fonts\\.example\\.test/", "X-Trace" to "first"),
            ),
            emptyList(),
        )
        MapRequestHook.attach(other, 1, 1, listOf(rule(origin, "X-API-Key" to "pk_second")), emptyList())
        MapRequestHook.attach(listener, 2, 1, listOf(rule("^https://staging\\.example\\.test/", "X-API-Key" to "pk_staging")), emptyList())
        val client = client()
        send(client, "https://tiles.example.test/v1/tiles/1/2/3.pbf")
        send(client, "https://fonts.example.test/0-255.pbf")
        send(client, "https://staging.example.test/v1/tiles/1/2/3.pbf")

        val (tile, font, staging) = reached
        assertEquals("pk_second", tile.header("X-API-Key"), "the map that held the hook last wins its origin")
        assertNull(tile.header("X-Share-Token"), "the credentials of two maps never mix")
        assertNull(tile.header("Cookie"))
        assertEquals("first", font.header("X-Trace"), "an address only the first map's rules find is the first map's")
        assertEquals("pk_staging", staging.header("X-API-Key"))

        // The second map's rules change: it keeps its place.
        MapRequestHook.attach(other, 1, 1, listOf(rule(origin, "X-API-Key" to "pk_second_again")), emptyList())
        send(client, "https://tiles.example.test/v1/tiles/1/2/4.pbf")
        assertEquals("pk_second_again", reached.last().header("X-API-Key"))

        // It lets go: the first map's credential is the origin's again.
        MapRequestHook.release(other, 1)
        send(client, "https://tiles.example.test/v1/tiles/1/2/5.pbf")
        assertEquals("share_first", reached.last().header("X-Share-Token"))
        assertNull(reached.last().header("X-API-Key"))
    }

    @Test
    fun failuresAndReportedAnswersAreHeardInOrderAndWakeOncePerBatch() {
        MapRequestHook.attach(listener, 1, 1, emptyList(), listOf("^https://tiles\\.example\\.test/"))
        send(client(status = 401), "https://tiles.example.test/1/2/3.pbf")
        send(client(status = 200), "https://tiles.example.test/1/2/4.pbf")
        send(client(status = 304), "https://tiles.example.test/1/2/5.pbf")
        send(client(status = 200), "https://fonts.example.test/0-255.pbf")
        send(client(status = 404), "https://fonts.example.test/256-511.pbf")
        send(client(status = 204), "https://tiles.example.test/1/2/6.pbf")
        assertEquals(1, wakes, "the first answer of a batch wakes the plugin, and the rest wait with it")
        assertEquals(
            listOf(
                MapRequestHook.Answer("https://tiles.example.test/1/2/3.pbf", 401),
                MapRequestHook.Answer("https://tiles.example.test/1/2/4.pbf", 200),
                MapRequestHook.Answer("https://tiles.example.test/1/2/5.pbf", 304),
                MapRequestHook.Answer("https://fonts.example.test/256-511.pbf", 404),
                MapRequestHook.Answer("https://tiles.example.test/1/2/6.pbf", 204),
            ),
            MapRequestHook.drain(listener),
        )
        assertTrue(MapRequestHook.drain(listener).isEmpty())

        send(client(status = 503), "https://tiles.example.test/1/2/7.pbf")
        assertEquals(2, wakes, "a drained batch wakes again with its next answer")
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/1/2/7.pbf", 503)), MapRequestHook.drain(listener))
    }

    @Test
    fun everyEngineWithAMapHearsEachFailureAndOnlyTheSuccessesItsMapsAskedFor() {
        MapRequestHook.attach(listener, 1, 1, emptyList(), listOf("^https://tiles\\.example\\.test/zones/"))
        MapRequestHook.attach(other, 7, 1, emptyList(), listOf("^https://tiles\\.example\\.test/trails/"))
        send(client(status = 403), "https://tiles.example.test/sprite.png")
        send(client(status = 200), "https://tiles.example.test/zones/1/2/3.pbf")
        send(client(status = 200), "https://tiles.example.test/trails/1/2/3.pbf")
        send(client(status = 200), "https://tiles.example.test/terrain/1/2/3.pbf")
        assertEquals(
            listOf(
                MapRequestHook.Answer("https://tiles.example.test/sprite.png", 403),
                MapRequestHook.Answer("https://tiles.example.test/zones/1/2/3.pbf", 200),
            ),
            MapRequestHook.drain(listener),
        )
        assertEquals(
            listOf(
                MapRequestHook.Answer("https://tiles.example.test/sprite.png", 403),
                MapRequestHook.Answer("https://tiles.example.test/trails/1/2/3.pbf", 200),
            ),
            MapRequestHook.drain(other),
        )
        assertEquals(1, wakes)
        assertEquals(1, otherWakes)
    }

    @Test
    fun anEngineWhoseBatchWasNeverDrainedStopsNoOtherFromWaking() {
        // The first engine hears an answer, and goes before its frame drains it.
        MapRequestHook.attach(listener, 1, 1, emptyList(), emptyList())
        send(client(status = 401), "https://tiles.example.test/1/2/3.pbf")
        assertEquals(1, wakes)
        MapRequestHook.attach(other, 1, 1, emptyList(), emptyList())
        MapRequestHook.releaseAll(listener)

        send(client(status = 401), "https://tiles.example.test/1/2/4.pbf")
        assertEquals(1, otherWakes, "the next engine's first answer wakes it")
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/1/2/4.pbf", 401)), MapRequestHook.drain(other))
        assertTrue(MapRequestHook.drain(listener).isEmpty(), "nothing waits for an engine with no map")

        // An engine whose maps all let go and one comes back starts afresh, and is woken again.
        MapRequestHook.attach(listener, 2, 1, emptyList(), emptyList())
        MapRequestHook.releaseAll(other)
        send(client(status = 403), "https://tiles.example.test/1/2/5.pbf")
        assertEquals(2, wakes)
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/1/2/5.pbf", 403)), MapRequestHook.drain(listener))
    }

    @Test
    fun aRequestThatReachedNoAnswerIsHeardWithNoStatusUnlessItWasWithdrawn() {
        MapRequestHook.attach(listener, 1, 1, emptyList(), emptyList())
        val unreachable = client(failure = { throw IOException("connection refused") })
        assertFailsWith<IOException> { send(unreachable, "https://tiles.example.test/1/2/3.pbf") }
        val withdrawn =
            client(failure = { chain ->
                chain.call().cancel()
                throw IOException("Canceled")
            })
        assertFailsWith<IOException> { send(withdrawn, "https://tiles.example.test/1/2/4.pbf") }
        assertEquals(listOf(MapRequestHook.Answer("https://tiles.example.test/1/2/3.pbf", null)), MapRequestHook.drain(listener))
    }

    @Test
    fun nothingIsHeardOnceTheEnginesMapsLetGo() {
        MapRequestHook.attach(listener, 1, 1, emptyList(), emptyList())
        MapRequestHook.releaseAll(listener)
        send(client(status = 401), "https://tiles.example.test/1/2/3.pbf")
        assertTrue(MapRequestHook.drain(listener).isEmpty())
        assertEquals(0, wakes)
    }

    @Test
    fun theHookIsHandedOverAsEachMapFirstHoldsItAndTheLastToLetGoGivesMapLibreBackItsClient() {
        val origin = "^https://tiles\\.example\\.test(?:[/?#]|$)"
        MapRequestHook.attach(listener, 1, 1, listOf(rule(origin, "X-API-Key" to "pk_test_abc")), emptyList())
        val installed = assertNotNull(slotted.single())
        assertEquals(20, installed.dispatcher.maxRequestsPerHost, "MapLibre's own defaults, where the app hands no client")
        assertSame(MapRequestHook.answers, installed.interceptors.first())
        assertSame(MapRequestHook.headers, installed.networkInterceptors.first())

        // New rules for a map that holds the hook hand nothing over again.
        MapRequestHook.attach(listener, 1, 1, listOf(rule(origin, "X-API-Key" to "pk_test_def")), emptyList())
        assertEquals(1, slotted.size)
        // A map first holding it hands the same client over again, putting back a hook maplibre_gl's HTTP
        // settings took off.
        MapRequestHook.attach(other, 1, 1, emptyList(), emptyList())
        assertEquals(2, slotted.size)
        assertSame(installed, slotted.last())

        MapRequestHook.release(listener, 1)
        assertEquals(2, slotted.size, "a map still holds the hook")
        MapRequestHook.release(other, 1)
        assertEquals(3, slotted.size)
        assertNull(slotted.last(), "MapLibre is given back its own default client")
        send(client(), "https://tiles.example.test/v1/tiles/1/2/3.pbf")
        assertNull(reached.single().header("X-API-Key"), "the credential never outlives the last map")
    }

    @Test
    fun theAppsOwnClientIsBuiltOnAndHandedBackAsTheLastMapGoes() {
        val app = Interceptor { chain -> chain.proceed(chain.request().newBuilder().header("X-App", "on").build()) }
        val base =
            OkHttpClient
                .Builder()
                .addInterceptor(app)
                .readTimeout(42, TimeUnit.SECONDS)
                .build()
        // What `MountayaElementsPlugin.okHttpClient` sets, read here without loading Flutter's embedding.
        MapRequestHook.base = base
        MapRequestHook.attach(listener, 1, 1, emptyList(), emptyList())
        val installed = assertNotNull(slotted.single())
        assertEquals(42_000, installed.readTimeoutMillis, "the app's client's settings hold")
        assertEquals(listOf(MapRequestHook.answers, app), installed.interceptors, "the hook ahead of the app's own")
        assertSame(MapRequestHook.headers, installed.networkInterceptors.first())

        MapRequestHook.releaseAll(listener)
        assertSame(base, slotted.last(), "MapLibre is given back the app's client")
    }

    @Test
    fun anAnswerCarriesTheCredentialItsRequestLeftUnderToTheEngineOfTheMapWhoseRulesGaveIt() {
        val origin = "^https://tiles\\.example\\.test(?:[/?#]|$)"
        MapRequestHook.attach(listener, 1, 3, listOf(rule(origin, "X-Share-Token" to "share_abc", "Cookie" to "visitor=1")), emptyList())
        MapRequestHook.attach(other, 5, 9, listOf(rule("^https://fonts\\.example\\.test/", "X-Trace" to "other")), emptyList())
        send(client(status = 401), "https://tiles.example.test/v1/tiles/zones/1/2/3.pbf")

        // The visitor's cookie moved and Dart handed it over under a new number.
        MapRequestHook.attach(listener, 1, 4, listOf(rule(origin, "X-Share-Token" to "share_abc", "Cookie" to "visitor=2")), emptyList())
        send(client(status = 401), "https://tiles.example.test/v1/tiles/zones/1/2/4.pbf")
        send(client(status = 404), "https://elsewhere.example.test/sprite.png")
        assertFailsWith<IOException> {
            send(client(failure = { throw IOException("connection reset") }), "https://tiles.example.test/v1/tiles/zones/1/2/5.pbf")
        }
        send(client(status = 403), "https://fonts.example.test/0-255.pbf")

        assertEquals(
            listOf(
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/3.pbf", 401, map = 1, credential = 3),
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/4.pbf", 401, map = 1, credential = 4),
                MapRequestHook.Answer("https://elsewhere.example.test/sprite.png", 404),
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/5.pbf", null, map = 1, credential = 4),
                MapRequestHook.Answer("https://fonts.example.test/0-255.pbf", 403),
            ),
            MapRequestHook.drain(listener),
            "the engine whose map's rules gave a request its headers hears their number with its answer",
        )
        assertEquals(
            listOf(
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/3.pbf", 401),
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/4.pbf", 401),
                MapRequestHook.Answer("https://elsewhere.example.test/sprite.png", 404),
                MapRequestHook.Answer("https://tiles.example.test/v1/tiles/zones/1/2/5.pbf", null),
                MapRequestHook.Answer("https://fonts.example.test/0-255.pbf", 403, map = 5, credential = 9),
            ),
            MapRequestHook.drain(other),
            "another engine hears no number of a map not its own",
        )
    }

    @Test
    fun aRedirectToAnotherHostCarriesNoCredentialAndAFailureIsHeardAtTheAddressAsked() {
        LoopbackServer().use { server ->
            val asked = "http://127.0.0.1:${server.port}"
            val elsewhere = "http://localhost:${server.port}"
            server.answer("/style.json", 302, "Location" to "$elsewhere/landing/style.json")
            server.answer("/landing/style.json", 503)
            MapRequestHook.attach(
                listener,
                1,
                1,
                listOf(rule("^" + Regex.escape(asked) + "(?:[/?#]|$)", "X-API-Key" to "pk_test_abc")),
                emptyList(),
            )
            val installed = assertNotNull(slotted.single())
            installed.newCall(Request.Builder().url("$asked/style.json").build()).execute().close()

            val (first, second) = server.requests
            assertEquals("/style.json", first.first)
            assertEquals("pk_test_abc", first.second["x-api-key"])
            assertEquals("/landing/style.json", second.first)
            assertNull(second.second["x-api-key"], "the credential does not follow the redirect to another host")
            assertEquals(
                listOf(MapRequestHook.Answer("$asked/style.json", 503)),
                MapRequestHook.drain(listener),
                "the failure is heard at the address MapLibre asked for",
            )
        }
    }
}

/**
 * A loopback HTTP server answering each path a test names, recording each request's path and its headers
 * by their lowercased names, on every address of the host, so `127.0.0.1` and `localhost` are two hosts of
 * one server.
 */
private class LoopbackServer : AutoCloseable {
    private val socket = ServerSocket(0)
    private val answers = Collections.synchronizedMap(mutableMapOf<String, Pair<Int, List<Pair<String, String>>>>())

    /** Every request the server read, in order: its path and its headers. */
    val requests: MutableList<Pair<String, Map<String, String>>> = Collections.synchronizedList(mutableListOf())

    val port: Int get() = socket.localPort

    init {
        thread(isDaemon = true) {
            while (!socket.isClosed) {
                val connection =
                    try {
                        socket.accept()
                    } catch (closed: IOException) {
                        break
                    }
                thread(isDaemon = true) { serve(connection) }
            }
        }
    }

    /** Answers [path] with [status] and [headers], and an empty body. */
    fun answer(
        path: String,
        status: Int,
        vararg headers: Pair<String, String>,
    ) {
        answers[path] = status to headers.toList()
    }

    private fun serve(connection: Socket) {
        connection.use {
            val reader = BufferedReader(InputStreamReader(it.getInputStream(), Charsets.ISO_8859_1))
            val output = it.getOutputStream()
            while (true) {
                val line = reader.readLine() ?: return
                if (line.isEmpty()) continue
                val path = line.split(' ').getOrNull(1) ?: return
                val headers = mutableMapOf<String, String>()
                while (true) {
                    val header = reader.readLine() ?: return
                    if (header.isEmpty()) break
                    val colon = header.indexOf(':')
                    if (colon > 0) headers[header.substring(0, colon).trim().lowercase()] = header.substring(colon + 1).trim()
                }
                requests.add(path to headers)
                val (status, extra) = answers[path] ?: (404 to emptyList())
                val head =
                    buildString {
                        append("HTTP/1.1 $status Status\r\n")
                        for ((name, value) in extra) append("$name: $value\r\n")
                        append("Content-Length: 0\r\n\r\n")
                    }
                output.write(head.toByteArray(Charsets.ISO_8859_1))
                output.flush()
            }
        }
    }

    override fun close() = socket.close()
}
