package com.mountaya.flutter.navigation

import android.media.AudioManager
import android.speech.tts.TextToSpeech
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * Reads what the speech answers Dart for an engine that started or did not, and for an audio focus
 * the system granted or refused, on the JVM: the parts of the native side that need no platform to
 * answer. Saying a sentence reads the platform and runs on a device.
 */
internal class PlatformSpeechTest {
    @Test
    fun anEngineThatStartedIsAnsweredStarted() {
        assertEquals(SpeechStartMessage(isStarted = true), startOf(TextToSpeech.SUCCESS))
    }

    @Test
    fun anEngineThatFailedToStartIsAnsweredUnavailableWithItsStatus() {
        val start = startOf(TextToSpeech.ERROR)
        assertEquals(false, start.isStarted)
        assertEquals("TextToSpeech started with status ${TextToSpeech.ERROR}", start.detail)
        assertEquals("no text-to-speech engine is bound", startOf(null).detail)
    }

    @Test
    fun aSentenceSaidToAnEngineThatDidNotStartFailsAsUnavailable() {
        val answer = unavailableOf(TextToSpeech.ERROR).getOrThrow()
        assertEquals(SpeechOutcomeMessage.FAILED, answer.outcome)
        assertEquals(SpeechFailureMessage.ENGINE_UNAVAILABLE, answer.failure)
        assertNotNull(answer.detail)
    }

    @Test
    fun aRefusedFocusIsCarriedByTheSentenceSaidAllTheSame() {
        val refusal = focusRefusalOf(AudioManager.AUDIOFOCUS_REQUEST_FAILED)
        assertNotNull(refusal)
        assertTrue(refusal.contains("AUDIOFOCUS_REQUEST_FAILED"))
        val answer = answerOf(SpeechOutcomeMessage.SPOKEN, refusal).getOrThrow()
        assertEquals(SpeechOutcomeMessage.SPOKEN, answer.outcome)
        assertEquals(SpeechFailureMessage.AUDIO_REFUSED, answer.failure)
        assertEquals(refusal, answer.detail)
    }

    @Test
    fun aGrantedOrDelayedFocusRefusesNothing() {
        assertNull(focusRefusalOf(AudioManager.AUDIOFOCUS_REQUEST_GRANTED))
        assertNull(focusRefusalOf(AudioManager.AUDIOFOCUS_REQUEST_DELAYED))
        assertEquals(SpeechAnswerMessage(SpeechOutcomeMessage.SPOKEN), answerOf(SpeechOutcomeMessage.SPOKEN).getOrThrow())
    }
}
