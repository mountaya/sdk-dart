package com.mountaya.flutter.navigation

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.util.Locale
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger

/**
 * PlatformSpeech says each sentence through the platform's text-to-speech, in the voice of the
 * language Dart names, and reports what became of it: spoken, interrupted, unavailable where the
 * engine holds no voice for that language, or failed where the engine could not say it. Dart
 * chooses any fallback language; this side chooses none.
 *
 * The speech engine starts in a service of its own, which takes a moment, so a sentence said before
 * it has started waits for it rather than being dropped, and `prepare` answers once it has started
 * or failed to. An engine that failed to start says nothing: `prepare` answers so, and each sentence
 * settles as failed with the failure, `engineUnavailable`, which Dart tells once. While it speaks it
 * holds transient audio focus as navigation guidance, so other apps lower what they play, and lets it
 * go half a second after the last sentence ends; another app taking the focus, for good
 * (`AUDIOFOCUS_LOSS`) or for a moment (`AUDIOFOCUS_LOSS_TRANSIENT`), a call or another app's own
 * prompt, hushes it, each sentence waiting settled as interrupted, as SPEC.md section 8 admits. A
 * focus the system refuses leaves the sentence said over other apps' audio, and its answer carries
 * the refusal, `audioRefused`, which Dart tells. A voice is looked up and each sentence handed to the
 * engine on a thread of its own, in order, never on the main thread, since each is a call into the
 * engine's service.
 *
 * Flutter hands it every message on the main thread, where it keeps what waits to be said. It decides
 * nothing but the half second and the hush on a loss of focus, which SPEC.md section 8 admits with
 * their reason: what each failure means, and how often it is told, is Dart's.
 */
internal class PlatformSpeech(
    private val context: Context,
) : SpeechHostApi {
    private val main = Handler(Looper.getMainLooper())

    /** Where a voice is looked up and each sentence handed to the engine, in order. */
    private val voices: ExecutorService = Executors.newSingleThreadExecutor()
    private val focus = AudioFocus(context) { main.post { hush() } }
    private val progress = Progress()
    private var engine: TextToSpeech? = null

    /** Whether the engine started: null while it starts. */
    private var ready: Boolean? = null

    /** The status the engine reported as it started, or null while it starts. */
    private var startStatus: Int? = null

    /** The sentences said before the engine started. */
    private val queued = ArrayDeque<Sentence>()

    /** The answers `prepare` owes once the engine reports whether it started. */
    private val preparing = ArrayList<(Result<SpeechStartMessage>) -> Unit>()

    /** The answer each sentence handed to the engine is owed, by its utterance id. */
    private val waiting = HashMap<String, (Result<SpeechAnswerMessage>) -> Unit>()

    /** What the system said as it refused the audio focus for a sentence, by its utterance id. */
    private val refusals = HashMap<String, String>()

    /** Counts the hushes, so a sentence handed on before one is not said after it. */
    private val generation = AtomicInteger()
    private var count = 0L
    private val releaseFocus = Runnable { if (isIdle()) voices.execute { focus.release() } }

    override fun prepare(callback: (Result<SpeechStartMessage>) -> Unit) {
        start()
        when (ready) {
            null -> preparing += callback
            else -> callback(Result.success(startOf(startStatus)))
        }
    }

    override fun say(
        text: String,
        language: String?,
        callback: (Result<SpeechAnswerMessage>) -> Unit,
    ) {
        main.removeCallbacks(releaseFocus)
        count += 1
        val sentence = Sentence("mountaya-speech-$count", text, language, callback, generation.get())
        start()
        if (ready == null) queued.addLast(sentence) else speak(sentence)
    }

    override fun hush() {
        generation.incrementAndGet()
        val settled = waiting.entries.map { (id, callback) -> callback to refusals.remove(id) } + queued.map { it.callback to null }
        waiting.clear()
        queued.clear()
        refusals.clear()
        settled.forEach { (callback, refusal) -> callback(answerOf(SpeechOutcomeMessage.INTERRUPTED, refusal)) }
        main.removeCallbacks(releaseFocus)
        val engine = engine.takeIf { ready == true }
        voices.execute {
            engine?.stop()
            focus.release()
        }
    }

    override fun close() {
        hush()
        val engine = engine
        this.engine = null
        ready = null
        startStatus = null
        val prepared = preparing.toList()
        preparing.clear()
        // A close before the engine reported answers as a start that never came.
        prepared.forEach { it(Result.success(startOf(null))) }
        voices.execute { engine?.shutdown() }
    }

    /** Closes the speech and ends its thread, as the engine the plugin answers goes. */
    fun shutDown() {
        close()
        voices.shutdown()
    }

    /** The platform's speech engine, started on the first message. */
    private fun start(): TextToSpeech {
        engine?.let { return it }
        ready = null
        startStatus = null
        val created = TextToSpeech(context.applicationContext) { status -> main.post { started(status) } }
        engine = created
        return created
    }

    /**
     * Hands on what was said while the engine started, now that it has started or failed to, and
     * answers each `prepare` that waited.
     */
    private fun started(status: Int) {
        val engine = engine ?: return
        startStatus = status
        ready = status == TextToSpeech.SUCCESS
        if (ready == true) {
            engine.setOnUtteranceProgressListener(progress)
            engine.setAudioAttributes(focus.attributes)
        }
        val prepared = preparing.toList()
        preparing.clear()
        prepared.forEach { it(Result.success(startOf(status))) }
        val sentences = queued.toList()
        queued.clear()
        sentences.forEach(::speak)
    }

    /** Hands [sentence] to the engine, in the voice of its language, after anything handed before it. */
    private fun speak(sentence: Sentence) {
        val engine = engine
        if (engine == null || ready != true) {
            sentence.callback(unavailableOf(startStatus))
            releaseWhenIdle()
            return
        }
        waiting[sentence.id] = sentence.callback
        voices.execute {
            if (sentence.generation != generation.get()) {
                main.post { settle(sentence.id, SpeechOutcomeMessage.INTERRUPTED) }
                return@execute
            }
            if (!voice(engine, sentence.language)) {
                main.post { settle(sentence.id, SpeechOutcomeMessage.UNAVAILABLE) }
                return@execute
            }
            // Posted before the sentence is handed on, so it is kept before any answer to it lands.
            focus.take()?.let { refusal -> main.post { if (sentence.id in waiting) refusals[sentence.id] = refusal } }
            if (engine.speak(sentence.text, TextToSpeech.QUEUE_ADD, null, sentence.id) == TextToSpeech.ERROR) {
                main.post { settle(sentence.id, SpeechOutcomeMessage.FAILED) }
            }
        }
    }

    /**
     * Sets the engine's voice to [language]'s, a BCP 47 tag, or to the engine's own default where it
     * is null, answering whether the engine holds a voice for it.
     */
    private fun voice(
        engine: TextToSpeech,
        language: String?,
    ): Boolean {
        if (language == null) {
            engine.defaultVoice?.let { engine.voice = it }
            return true
        }
        val locale = Locale.forLanguageTag(language)
        if (engine.isLanguageAvailable(locale) < TextToSpeech.LANG_AVAILABLE) return false
        return engine.setLanguage(locale) >= TextToSpeech.LANG_AVAILABLE
    }

    /** Answers the sentence [id] names with [outcome], and the refusal of its audio where the system refused it, once. */
    private fun settle(
        id: String,
        outcome: SpeechOutcomeMessage,
    ) {
        val callback = waiting.remove(id) ?: return
        callback(answerOf(outcome, refusals.remove(id)))
        releaseWhenIdle()
    }

    private fun isIdle(): Boolean = waiting.isEmpty() && queued.isEmpty()

    /** Lets the audio focus go half a second after the last sentence ends, unless another is said meanwhile. */
    private fun releaseWhenIdle() {
        if (!isIdle()) return
        main.removeCallbacks(releaseFocus)
        main.postDelayed(releaseFocus, FOCUS_RELEASE_MILLISECONDS)
    }

    /** A sentence to say, and the answer it is owed. */
    private class Sentence(
        val id: String,
        val text: String,
        val language: String?,
        val callback: (Result<SpeechAnswerMessage>) -> Unit,
        val generation: Int,
    )

    /** What the engine tells of each sentence, on a thread of its own, handed to the main thread. */
    private inner class Progress : UtteranceProgressListener() {
        override fun onStart(utteranceId: String) {
            main.post { main.removeCallbacks(releaseFocus) }
        }

        override fun onDone(utteranceId: String) {
            main.post { settle(utteranceId, SpeechOutcomeMessage.SPOKEN) }
        }

        @Deprecated("The platform calls it where it calls no other onError.")
        override fun onError(utteranceId: String) {
            main.post { settle(utteranceId, SpeechOutcomeMessage.FAILED) }
        }

        override fun onError(
            utteranceId: String,
            errorCode: Int,
        ) {
            main.post { settle(utteranceId, SpeechOutcomeMessage.FAILED) }
        }

        override fun onStop(
            utteranceId: String,
            interrupted: Boolean,
        ) {
            main.post { settle(utteranceId, SpeechOutcomeMessage.INTERRUPTED) }
        }
    }
}

/**
 * How long after the last sentence ends the audio focus is let go, a timing SPEC.md section 8 gives
 * this side, since the release waits on the engine's own word that a sentence started.
 */
private const val FOCUS_RELEASE_MILLISECONDS = 500L

/**
 * [outcome] as the channel answers a sentence, with [refusal], what the system said as it refused the
 * audio focus for it, where it did: a focus refused leaves the sentence said over other apps' audio,
 * which an app in the background still plays, and the refusal is Dart's to tell.
 */
internal fun answerOf(
    outcome: SpeechOutcomeMessage,
    refusal: String? = null,
): Result<SpeechAnswerMessage> =
    Result.success(
        if (refusal == null) {
            SpeechAnswerMessage(outcome)
        } else {
            SpeechAnswerMessage(outcome, SpeechFailureMessage.AUDIO_REFUSED, refusal)
        },
    )

/**
 * The answer of a sentence said to an engine that did not start, [status] the one it reported, or
 * null where none is bound: not said, and the failure Dart tells once.
 */
internal fun unavailableOf(status: Int?): Result<SpeechAnswerMessage> =
    Result.success(SpeechAnswerMessage(SpeechOutcomeMessage.FAILED, SpeechFailureMessage.ENGINE_UNAVAILABLE, unstartedDetail(status)))

/** What `prepare` answers once the engine reported [status], or where none is bound, null. */
internal fun startOf(status: Int?): SpeechStartMessage =
    if (status == TextToSpeech.SUCCESS) SpeechStartMessage(isStarted = true) else SpeechStartMessage(isStarted = false, detail = unstartedDetail(status))

/** What the platform said of an engine that did not start, [status] the one it reported. */
private fun unstartedDetail(status: Int?): String =
    if (status == null) "no text-to-speech engine is bound" else "TextToSpeech started with status $status"

/**
 * What the system said as it answered a request for the audio focus with [result], where it refused
 * it, or null where it granted it or will.
 */
internal fun focusRefusalOf(result: Int): String? =
    if (result == AudioManager.AUDIOFOCUS_REQUEST_FAILED) "AudioManager refused the audio focus (AUDIOFOCUS_REQUEST_FAILED)" else null

/**
 * AudioFocus takes transient audio focus as navigation guidance, so other apps lower what they play
 * while a sentence is said, and lets it go. It is taken and let go on the speech's own thread, and
 * tells [lost] where another app takes the focus from it.
 */
private class AudioFocus(
    context: Context,
    private val lost: () -> Unit,
) : AudioManager.OnAudioFocusChangeListener {
    private val manager: AudioManager? = context.getSystemService(AudioManager::class.java)

    /** What the speech plays as: navigation guidance, in words. */
    val attributes: AudioAttributes =
        AudioAttributes
            .Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
    private var request: AudioFocusRequest? = null
    private var held = false

    /**
     * Takes the focus, where it is not held already, answering what the system said as it refused
     * it, or null where it is held.
     */
    @Synchronized
    fun take(): String? {
        val manager = manager ?: return null
        if (held) return null
        val result =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val request =
                    AudioFocusRequest
                        .Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                        .setAudioAttributes(attributes)
                        .setOnAudioFocusChangeListener(this)
                        .build()
                this.request = request
                manager.requestAudioFocus(request)
            } else {
                @Suppress("DEPRECATION")
                manager.requestAudioFocus(this, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            }
        // A focus refused leaves the sentence said over other apps' audio rather than not at all.
        held = result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        return focusRefusalOf(result)
    }

    /** Lets the focus go, where it is held. */
    @Synchronized
    fun release() {
        val manager = manager ?: return
        if (!held) return
        held = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            request?.let(manager::abandonAudioFocusRequest)
            request = null
        } else {
            @Suppress("DEPRECATION")
            manager.abandonAudioFocus(this)
        }
    }

    override fun onAudioFocusChange(focusChange: Int) {
        if (focusChange == AudioManager.AUDIOFOCUS_LOSS || focusChange == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) {
            lost()
        }
    }
}
