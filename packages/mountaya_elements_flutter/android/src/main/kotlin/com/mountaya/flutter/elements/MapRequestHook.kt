package com.mountaya.flutter.elements

import okhttp3.Call
import okhttp3.Dispatcher
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import org.maplibre.android.module.http.HttpRequestUtil
import java.io.IOException
import java.util.Collections
import java.util.WeakHashMap
import java.util.regex.Pattern
import java.util.regex.PatternSyntaxException

/**
 * MapRequestHook is MapLibre's one request hook on Android, held for the process: two interceptors of
 * the hook's own on the client MapLibre fetches with, for a style, a tile, a sprite or a glyph, which
 * it installs in MapLibre's one slot for it, `HttpRequestUtil.setOkHttpClient`.
 *
 * Every live map holds it under a number of its own, in every Flutter engine of the process, and it
 * reads the platform and decides nothing. [headers] gives each request the headers of the map that
 * held the hook last among those one of whose rules finds the request's address, each of that map's
 * rules finding it in the order Dart wrote them, as the request goes out on the network, so a
 * redirect is held to the rules at its own address. A request one of those rules blocks is never
 * sent: [answers] fails it before it touches the network, and a redirect leading to such an address
 * is failed as its hop would go out. [answers] hears each request's answer once, at the address
 * MapLibre asked for whatever redirect it followed: an answer of 400 or more, and a request that
 * reached no answer, the connection failing or a rule blocking it, are heard with the status, none
 * for the second, unless MapLibre withdrew the request, a tile no longer wanted, which is no answer
 * at all; an answer of 200 to 299, or 304, is heard where one of the patterns a map asked to hear
 * finds its address, and an answer of 200 to 299 holding a TileJSON that states a credit is heard with
 * that credit by every engine. Each answer goes to every engine one of whose maps it may be, and what
 * it means is Dart's to decide; the engine whose map's rules gave the request its headers, as its last
 * hop went out on the network, hears with it that map's number and the number of the credential
 * those rules gave.
 *
 * The client MapLibre is handed is built on [base], the app's own where it hands one, the hook's two
 * interceptors ahead of the app's, and on MapLibre's own defaults otherwise, twenty requests to one
 * host at a time. It is handed over each time a map first holds the hook, which puts the hook back
 * where `maplibre_gl`'s own HTTP settings took it off, and as the last map lets go MapLibre is given
 * back the client the hook was built on, its own default where that is none, and no rule is applied:
 * the credential never outlives the last map.
 *
 * What an engine hears waits in order until [drain] hands it on, and its listener's wake is called on
 * a thread of OkHttp's as the first answer of a batch arrives, so the plugin tells Dart at most once a
 * frame. The maps are swapped whole and read on OkHttp's threads, so they are a volatile field holding
 * a list no one changes; what waits for each engine is guarded by one lock. An answer's address is
 * matched against the maps' patterns outside that lock, on the maps as they stand as it arrives, so a
 * tile no map asked to hear takes the lock no longer than a look at that list; where a map held or let
 * go of the hook in between, the address is matched again under the lock, so an answer goes to the
 * engines the maps holding the hook name as it is handed on, as though it were matched there.
 */
internal object MapRequestHook {
    /**
     * A rule as Dart hands it: the requests whose address its [pattern] finds, the [headers] each is given,
     * and whether it [blocks] them, a request it finds never sent.
     */
    class Rule(
        pattern: String,
        val headers: Map<String, String>,
        val blocks: Boolean = false,
    ) {
        /** The pattern as the platform reads it, or one that finds nothing where the platform cannot read it. */
        val pattern: Pattern = compiled(pattern)
    }

    /**
     * An answer the hook heard: the address of the request, the status its answer carried, or null where
     * none came, for the engine whose map's rules gave the request its headers, that map's number and the
     * number of the credential they gave, null for every other engine, and the credit a TileJSON the
     * answer held states, or null.
     */
    data class Answer(
        val url: String,
        val status: Int?,
        val map: Long? = null,
        val credential: Long? = null,
        val attribution: String? = null,
    )

    /**
     * Listener is where one Flutter engine hears what the hook heard for its maps: the answers wait for it
     * until [drain] hands them on, and [wake] is called as the first of a batch arrives.
     */
    class Listener(
        internal val wake: () -> Unit,
    ) {
        /** What waits to be handed on, guarded by the hook's lock. */
        internal val heard = ArrayList<Answer>()

        /** Whether [wake] was called for what waits, guarded by the hook's lock and cleared by [drain]. */
        internal var isWaking = false
    }

    /**
     * A map holding the hook: the engine it hears through, its number there, the number of the credential
     * its rules give, its rules and the patterns of the answers it hears.
     */
    private class Held(
        val listener: Listener,
        val map: Long,
        val credential: Long,
        val rules: List<Rule>,
        val reported: List<Pattern>,
    ) {
        /** Whether one of the map's rules finding [url] blocks it. */
        fun blocks(url: String): Boolean = rules.any { it.blocks && it.pattern.matcher(url).find() }
    }

    /** The client the hook handed MapLibre, and the app's own it was built on, or null for MapLibre's defaults. */
    private class Built(
        val base: OkHttpClient?,
        val client: OkHttpClient,
    )

    /** Guards what waits for each listener, the swap of [held] and [built]. */
    private val lock = Any()

    /** Every map holding the hook, in the order each first held it: the last holds it last. */
    @Volatile
    private var held: List<Held> = emptyList()

    /**
     * The map whose rules gave each call under way its headers, as its last hop went out on the network,
     * which its answer takes: both interceptors see the one call, and a call that never reaches the
     * network is never written.
     */
    private val signers: MutableMap<Call, Held> = Collections.synchronizedMap(WeakHashMap())

    private var built: Built? = null

    /**
     * The app's own client, which every request the map makes is sent through, or null for MapLibre's
     * defaults. It is read as a map first holds the hook (`MountayaElementsPlugin.okHttpClient`).
     */
    @Volatile
    var base: OkHttpClient? = null

    /**
     * Where a client is handed to MapLibre: its one slot, where null gives it back its own default. A test
     * on the host JVM, where MapLibre cannot load, records the clients here instead.
     */
    @Volatile
    internal var slot: (OkHttpClient?) -> Unit = { HttpRequestUtil.setOkHttpClient(it) }

    /**
     * Called as an answer's address was matched against the maps' patterns, outside the lock, and before the
     * lock is taken to hand it on: nothing here, and in a test on the host JVM a map that holds or lets go of
     * the hook in between, as another thread may.
     */
    @Volatile
    internal var matched: () -> Unit = {}

    /**
     * The network interceptor: each request as it goes out, each hop of a redirect included, given the headers of
     * the rules of the map whose rules win it, which map the call's answer is heard with.
     */
    val headers =
        Interceptor { chain ->
            val request = chain.request()
            val url = request.url.toString()
            val signer = signerOf(url, held)
            if (signer == null) signers.remove(chain.call()) else signers[chain.call()] = signer
            // A redirect to an address a rule blocks goes no further: it fails as a request that reached
            // no answer, which [answers] hears.
            if (signer?.blocks(url) == true) throw IOException(BLOCKED)
            chain.proceed(signed(request, signer))
        }

    /** The application interceptor: each request's answer, heard once whatever redirects it followed, at the address MapLibre asked for. */
    val answers =
        Interceptor { chain ->
            val request = chain.request()
            val url = request.url.toString()
            // A request a rule blocks never touches the network: it fails here, before any connection, and is
            // heard as one that reached no answer.
            val blocking = signerOf(url, held)
            if (blocking?.blocks(url) == true) {
                hear(Answer(url, null), blocking)
                throw IOException(BLOCKED)
            }
            val response =
                try {
                    chain.proceed(request)
                } catch (failure: IOException) {
                    val signer = signers.remove(chain.call())
                    if (!chain.call().isCanceled()) hear(Answer(url, null), signer)
                    throw failure
                }
            val signer = signers.remove(chain.call())
            val status = response.code
            if (status >= FIRST_FAILING_STATUS || isKept(status)) {
                hear(Answer(url, status, attribution = tileJsonCreditOf(response)), signer)
            }
            response
        }

    /**
     * The credit a TileJSON [response] holds states: an answer of 200 to 299 whose body, read up to
     * [MAX_TILE_JSON_BYTES] where its type names JSON or it opens with `{`, is a TileJSON naming its version
     * and a non-empty string `attribution`; null for every other answer.
     */
    private fun tileJsonCreditOf(response: Response): String? {
        if (response.code !in FIRST_KEPT_STATUS..LAST_KEPT_STATUS) return null
        val type = response.header("Content-Type")?.lowercase().orEmpty()
        return try {
            if (!type.contains("json") && response.peekBody(1).string() != "{") return null
            tileJsonAttribution(response.peekBody(MAX_TILE_JSON_BYTES).string())
        } catch (unread: IOException) {
            null
        }
    }

    /**
     * Has the map numbered [map] of [listener]'s engine hold the hook with [rules], whose headers Dart numbered
     * [credential], hearing the answers of 200 to 299, or 304, to the addresses the regular expressions
     * [reported] find. A map holding the hook for the first time holds it last, and MapLibre is handed the
     * hook's client; one that holds it already keeps its place, its rules replaced. It is called on the main
     * thread.
     */
    fun attach(
        listener: Listener,
        map: Long,
        credential: Long,
        rules: List<Rule>,
        reported: List<String>,
    ) {
        val next = Held(listener, map, credential, rules.toList(), reported.map(::compiled))
        val installing: OkHttpClient
        synchronized(lock) {
            val maps = held
            val index = maps.indexOfFirst { it.listener === listener && it.map == map }
            if (index >= 0) {
                held = maps.toMutableList().also { it[index] = next }
                return
            }
            if (maps.none { it.listener === listener }) {
                // What waits from before the engine's maps last let go is no map's.
                listener.heard.clear()
                listener.isWaking = false
            }
            held = maps + next
            installing = clientOn(base)
        }
        slot(installing)
    }

    /** Lets go of the hook for the map numbered [map] of [listener]'s engine. */
    fun release(
        listener: Listener,
        map: Long,
    ) = releaseWhere { it.listener === listener && it.map == map }

    /** Lets go of the hook for every map of [listener]'s engine, as the engine goes or its Dart side starts afresh. */
    fun releaseAll(listener: Listener) = releaseWhere { it.listener === listener }

    /** Hands on every answer heard for [listener]'s engine since the last drain, in the order they were heard. */
    fun drain(listener: Listener): List<Answer> =
        synchronized(lock) {
            val drained = listener.heard.toList()
            listener.heard.clear()
            listener.isWaking = false
            drained
        }

    /**
     * Returns [request] with the headers of the rules of the map that held the hook last among those one of
     * whose rules finds its address, each of its rules finding it in order, a later rule's set over an
     * earlier one's and over the request's own; a header OkHttp cannot send is left off.
     */
    fun signed(request: Request): Request = signed(request, signerOf(request.url.toString(), held))

    /** Returns [request] with the headers of the rules of [signer], each of its rules finding its address in order, or [request] itself where [signer] is null. */
    private fun signed(
        request: Request,
        signer: Held?,
    ): Request {
        if (signer == null) return request
        val url = request.url.toString()
        val signing = request.newBuilder()
        for (rule in signer.rules) {
            if (!rule.pattern.matcher(url).find()) continue
            for ((name, value) in rule.headers) {
                try {
                    signing.header(name, value)
                } catch (refused: IllegalArgumentException) {
                    // A name or a value no header carries: OkHttp refuses it, and it is left off.
                }
            }
        }
        return signing.build()
    }

    /** The map of [maps] that held the hook last among those one of whose rules finds [url], or null where none does. */
    private fun signerOf(
        url: String,
        maps: List<Held>,
    ): Held? = maps.lastOrNull { map -> map.rules.any { it.pattern.matcher(url).find() } }

    /** Lets go of every map [releases] names; where none holds the hook any more, MapLibre is given back the client it was built on. */
    private fun releaseWhere(releases: (Held) -> Boolean) {
        val restoring: OkHttpClient?
        synchronized(lock) {
            val maps = held
            val kept = maps.filterNot(releases)
            if (kept.size == maps.size) return
            held = kept
            for (map in maps) {
                if (kept.none { it.listener === map.listener }) {
                    map.listener.heard.clear()
                    map.listener.isWaking = false
                }
            }
            if (kept.isNotEmpty()) return
            signers.clear()
            restoring = built?.base
        }
        slot(restoring)
    }

    /**
     * Hands [answer] to every engine one of whose maps may be its own, waking each whose batch it opens; the
     * engine of [signer], the map whose rules gave the request its headers, hears that map's number and the
     * number of the credential they gave with it.
     */
    private fun hear(
        answer: Answer,
        signer: Held?,
    ) {
        val failed = answer.status.let { it == null || it >= FIRST_FAILING_STATUS }
        // A TileJSON's credit is every engine's: a style names its sources' TileJSONs, which no map knows
        // before the style loads.
        val toAll = failed || answer.attribution != null
        // The patterns are matched on the maps as they stand now, outside the lock: every tile of the base
        // map arrives here, and no other thread waits on the lock while they are.
        val maps = held
        val matching = listenersOf(answer.url, maps, toAll)
        matched()
        val woken = ArrayList<Listener>()
        synchronized(lock) {
            // A map held or let go of the hook since: the maps holding it now are matched instead.
            val listeners = if (held === maps) matching else listenersOf(answer.url, held, toAll)
            for (listener in listeners) {
                val signed = signer?.takeIf { it.listener === listener }
                listener.heard.add(if (signed == null) answer else answer.copy(map = signed.map, credential = signed.credential))
                if (!listener.isWaking) {
                    listener.isWaking = true
                    woken.add(listener)
                }
            }
        }
        for (listener in woken) listener.wake()
    }

    /**
     * The engines of [maps] the answer to [url] may be the map of, each once, in the order their maps first
     * held the hook: each engine one of whose maps' patterns finds [url], and every engine where [toAll].
     */
    private fun listenersOf(
        url: String,
        maps: List<Held>,
        toAll: Boolean,
    ): Set<Listener> {
        val listeners = LinkedHashSet<Listener>()
        for (map in maps) {
            if (map.listener in listeners) continue
            if (toAll || map.reported.any { it.matcher(url).find() }) listeners.add(map.listener)
        }
        return listeners
    }

    /** The client built on [base], the hook's interceptors ahead of the app's own, built again only where [base] changed. */
    private fun clientOn(base: OkHttpClient?): OkHttpClient {
        built?.let { if (it.base === base) return it.client }
        val builder =
            base?.newBuilder()
                ?: OkHttpClient.Builder().dispatcher(Dispatcher().apply { maxRequestsPerHost = MAX_REQUESTS_PER_HOST })
        builder.interceptors().add(0, answers)
        builder.networkInterceptors().add(0, headers)
        return builder.build().also { built = Built(base, it) }
    }

    /** Whether [status] is an answer that keeps a resource: 200 to 299, or 304, which keeps the one MapLibre holds. */
    private fun isKept(status: Int): Boolean = status in FIRST_KEPT_STATUS..LAST_KEPT_STATUS || status == NOT_MODIFIED

    /** [pattern] as the platform reads it, or a pattern that finds nothing where it cannot read it. */
    private fun compiled(pattern: String): Pattern =
        try {
            Pattern.compile(pattern)
        } catch (unread: PatternSyntaxException) {
            NOTHING
        }

    /** The requests MapLibre's own client sends to one host at a time. */
    private const val MAX_REQUESTS_PER_HOST = 20

    /** The least status of an answer that failed. */
    private const val FIRST_FAILING_STATUS = 400

    /** The least and the greatest status of an answer that succeeded. */
    private const val FIRST_KEPT_STATUS = 200
    private const val LAST_KEPT_STATUS = 299

    /** The status of an answer that keeps the resource the asker holds. */
    private const val NOT_MODIFIED = 304

    /** A pattern that finds nothing. */
    private val NOTHING: Pattern = Pattern.compile("(?!)")

    /** The most of a body read for the TileJSON it may hold: a TileJSON is small, and a larger body is none. */
    private const val MAX_TILE_JSON_BYTES = 256L * 1024L

    /** What a request a rule blocked fails with, which no network saw. */
    private const val BLOCKED = "The map's credential could not be read: the request was not sent."
}
