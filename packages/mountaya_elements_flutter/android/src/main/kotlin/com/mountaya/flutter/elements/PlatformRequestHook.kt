package com.mountaya.flutter.elements

import android.os.Handler
import android.os.Looper
import android.view.Choreographer

/**
 * PlatformRequestHook answers the channel's request hook on Android for one Flutter engine: it hands
 * [MapRequestHook] the rules of each of the engine's maps, lets go of them as each map goes, and tells
 * Dart what the hook heard for them, at most once a frame, through [flutter].
 *
 * It decides nothing: the rules are Dart's, and so is what each answer means. Flutter hands it every
 * message on the main thread, where it tells Dart too; the hook wakes it from OkHttp's threads, and it
 * waits for the next frame there before it drains what the hook heard, so a storm of answers is one
 * message a frame.
 */
internal class PlatformRequestHook(
    private val flutter: MapRequestFlutterApi,
) : MapRequestHostApi {
    private val main = Handler(Looper.getMainLooper())
    private var isAwaitingFrame = false
    private var isClosed = false

    /** Where the hook hands what it heard for this engine's maps, waking it on a thread of OkHttp's. */
    private val listener = MapRequestHook.Listener { main.post { awaitFrame() } }

    private val frame = Choreographer.FrameCallback { tell() }

    override fun setRules(
        map: Long,
        credential: Long,
        rules: List<MapHeaderRuleMessage>,
        reported: List<String>,
    ) {
        if (isClosed) return
        MapRequestHook.attach(
            listener,
            map,
            credential,
            rules.map { MapRequestHook.Rule(it.pattern, it.headers, it.blocks) },
            reported,
        )
    }

    override fun release(map: Long) {
        if (isClosed) return
        MapRequestHook.release(listener, map)
    }

    override fun releaseAll() {
        if (isClosed) return
        MapRequestHook.releaseAll(listener)
    }

    /** Lets go of the hook for every map of the engine and stops telling Dart, as the engine the plugin answers goes. */
    fun close() {
        isClosed = true
        MapRequestHook.releaseAll(listener)
        if (isAwaitingFrame) Choreographer.getInstance().removeFrameCallback(frame)
        isAwaitingFrame = false
    }

    private fun awaitFrame() {
        if (isAwaitingFrame || isClosed) return
        isAwaitingFrame = true
        Choreographer.getInstance().postFrameCallback(frame)
    }

    private fun tell() {
        isAwaitingFrame = false
        if (isClosed) return
        val answers = MapRequestHook.drain(listener)
        if (answers.isEmpty()) return
        flutter.answered(answers.map { MapAnswerMessage(it.url, it.status?.toLong(), it.map, it.credential, it.attribution) }) {
            // Dart gone, or no map listening: what it was told is dropped, as an answer no map hears.
        }
    }
}
