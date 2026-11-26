import AVFoundation
import Foundation

/// PlatformSpeech says each sentence through the system's speech synthesizer, in the voice of the
/// language Dart names, and reports what became of it: spoken, interrupted, or unavailable where
/// the device holds no voice for that language. Dart chooses any fallback language; this side
/// chooses none.
///
/// While it speaks it holds the audio session in the voice-prompt mode, lowering the audio other
/// apps play and interrupting the spoken audio they play, such as a podcast, and lets it go half a
/// second after the last sentence ends. An interruption of the audio session as it begins, a call or
/// an alarm, hushes it, each sentence waiting or still being looked up settled as interrupted, as
/// Android's loss of the audio focus does. The voice for a language is looked up off the main thread,
/// since the first lookup reads the system's voice catalogue and can take seconds; the session is
/// taken there too. A session the system refuses, as it refuses an app in the background that
/// declares no `audio` background mode, and one a call holds, is told with the sentence's answer,
/// the failure `audioRefused` and what the session threw, and the sentence is said all the same,
/// over other apps' audio, or unheard. The synthesizer always starts, so `prepare` answers it
/// started.
///
/// Flutter hands it every message on the main thread, where it keeps what waits to be said. It
/// decides nothing but the half second and the hush on an interruption, which SPEC.md section 8
/// admits with their reason: what each failure means, and how often it is told, is Dart's.
final class PlatformSpeech: NSObject, SpeechHostApi, AVSpeechSynthesizerDelegate {
  /// voices is where a voice is looked up and the audio session taken and let go, in order.
  private let voices = DispatchQueue(label: "com.mountaya.flutter.navigation.speech")
  /// session is the audio session, touched on `voices` alone.
  private let session = AudioSessionFocus()
  private var synthesizer: AVSpeechSynthesizer?
  /// waiting holds each sentence handed to the synthesizer and the answer it is owed.
  private var waiting: [ObjectIdentifier: Waiting] = [:]
  /// lookups counts the sentences whose voice is being looked up.
  private var lookups = 0
  /// generation counts the hushes, so a sentence looked up before one is not said after it.
  private var generation = 0
  private var release: DispatchWorkItem?

  override init() {
    super.init()
    NotificationCenter.default.addObserver(
      self, selector: #selector(interrupted(_:)),
      name: AVAudioSession.interruptionNotification, object: nil)
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  // MARK: - SpeechHostApi

  func prepare(completion: @escaping (Result<SpeechStartMessage, Error>) -> Void) {
    _ = currentSynthesizer()
    completion(.success(SpeechStartMessage(isStarted: true)))
  }

  func say(
    text: String, language: String?,
    completion: @escaping (Result<SpeechAnswerMessage, Error>) -> Void
  ) {
    let generation = self.generation
    release?.cancel()
    release = nil
    lookups += 1
    let session = self.session
    voices.async { [weak self] in
      // A language the device holds no voice for is unavailable; no language is the system's
      // own voice.
      let voice = language.map { AVSpeechSynthesisVoice(language: $0) }
      let speakable = voice.map { $0 != nil } ?? true
      let refusal = speakable ? session.take() : nil
      DispatchQueue.main.async {
        guard let self else {
          completion(.success(answerOf(.interrupted, refusal: refusal)))
          return
        }
        self.lookups -= 1
        guard generation == self.generation else {
          completion(.success(answerOf(.interrupted, refusal: refusal)))
          self.releaseWhenIdle()
          return
        }
        guard speakable else {
          completion(.success(SpeechAnswerMessage(outcome: .unavailable)))
          self.releaseWhenIdle()
          return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice ?? nil
        self.waiting[ObjectIdentifier(utterance)] = Waiting(
          utterance: utterance, audioRefusal: refusal, completion: completion)
        self.currentSynthesizer().speak(utterance)
      }
    }
  }

  func hush() throws {
    generation += 1
    synthesizer?.stopSpeaking(at: .immediate)
    let settled = waiting.values
    waiting = [:]
    for sentence in settled {
      sentence.answer(.interrupted)
    }
    release?.cancel()
    release = nil
    let session = self.session
    voices.async { session.release() }
  }

  func close() throws {
    try hush()
    synthesizer?.delegate = nil
    synthesizer = nil
  }

  /// shutDown closes the speech, as the engine the plugin answers goes.
  func shutDown() {
    try? close()
  }

  // MARK: - AVSpeechSynthesizerDelegate

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    onMain { $0.settle(utterance, .spoken) }
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    onMain { $0.settle(utterance, .interrupted) }
  }

  // MARK: - The platform

  /// interrupted hushes as the system takes the audio, for a call or an alarm.
  @objc private func interrupted(_ notification: Notification) {
    guard
      let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
      AVAudioSession.InterruptionType(rawValue: raw) == .began
    else { return }
    onMain { try? $0.hush() }
  }

  /// currentSynthesizer is the system's speech synthesizer, made on the first sentence.
  private func currentSynthesizer() -> AVSpeechSynthesizer {
    if let synthesizer { return synthesizer }
    let synthesizer = AVSpeechSynthesizer()
    synthesizer.delegate = self
    self.synthesizer = synthesizer
    return synthesizer
  }

  /// settle answers the sentence `utterance` says with `outcome`, once.
  private func settle(_ utterance: AVSpeechUtterance, _ outcome: SpeechOutcomeMessage) {
    guard let sentence = waiting.removeValue(forKey: ObjectIdentifier(utterance)) else { return }
    sentence.answer(outcome)
    releaseWhenIdle()
  }

  /// releaseWhenIdle lets the audio session go half a second after the last sentence ends, unless
  /// another is said meanwhile, a timing SPEC.md section 8 gives this side, since the release
  /// waits on the synthesizer's own word that it has gone quiet.
  private func releaseWhenIdle() {
    guard waiting.isEmpty, lookups == 0 else { return }
    release?.cancel()
    let session = self.session
    let item = DispatchWorkItem { [weak self] in
      guard let self, self.waiting.isEmpty, self.lookups == 0,
        !(self.synthesizer?.isSpeaking ?? false)
      else { return }
      self.voices.async { session.release() }
    }
    release = item
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(500), execute: item)
  }

  /// onMain runs `body` on the main thread, where the speech keeps what waits to be said.
  private func onMain(_ body: @escaping (PlatformSpeech) -> Void) {
    if Thread.isMainThread {
      body(self)
    } else {
      DispatchQueue.main.async { [weak self] in
        if let self { body(self) }
      }
    }
  }
}

/// Waiting is a sentence handed to the synthesizer, the refusal of its audio where the system
/// refused it, and the answer it is owed.
private struct Waiting {
  let utterance: AVSpeechUtterance
  let audioRefusal: String?
  let completion: (Result<SpeechAnswerMessage, Error>) -> Void

  /// answer answers the sentence with `outcome`, and the refusal of its audio.
  func answer(_ outcome: SpeechOutcomeMessage) {
    completion(.success(answerOf(outcome, refusal: audioRefusal)))
  }
}

/// answerOf is `outcome` as the channel answers a sentence, with `refusal`, what the audio session
/// threw as it refused to become active for it, where it did, which Dart tells as `audioRefused`.
private func answerOf(_ outcome: SpeechOutcomeMessage, refusal: String?) -> SpeechAnswerMessage {
  guard let refusal else { return SpeechAnswerMessage(outcome: outcome) }
  return SpeechAnswerMessage(outcome: outcome, failure: .audioRefused, detail: refusal)
}

/// AudioSessionFocus takes the shared audio session for a voice prompt, lowering other apps'
/// audio, and lets it go, telling them to resume. It is touched on one serial queue alone.
private final class AudioSessionFocus {
  private var held = false

  /// take makes the session the voice prompt's, where it is not already, and answers what the
  /// system said as it refused it, or nil where the session is the voice prompt's.
  func take() -> String? {
    guard !held else { return nil }
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(
        .playback, mode: .voicePrompt,
        options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
      try session.setActive(true)
      held = true
      return nil
    } catch {
      // The sentence is said over other apps' audio rather than not at all, and the refusal is
      // told with its answer: in the background, an app that declares no `audio` mode is refused
      // the session, and the sentence is not heard.
      let refusal = error as NSError
      return "\(refusal.domain) \(refusal.code): \(refusal.localizedDescription)"
    }
  }

  /// release lets the session go and tells other apps to resume, where it was taken.
  func release() {
    guard held else { return }
    do {
      try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
      held = false
    } catch {
      // The session still plays; the next release tries again.
    }
  }
}
