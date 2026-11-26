/// Which failure of the platform's speech a `SpeechException` is, named alike in all three SDKs:
/// `sdk-kotlin`'s `SpeechException.Kind` and `sdk-swift`'s `SpeechError.Kind`.
///
/// It is open, as `LocationExceptionKind` is: the set grows where the speech meets another failure, so a
/// `switch` over it ends in a default arm. It is erased at run time, so a caller compares values.
extension type const SpeechExceptionKind._(String value) {
  /// The platform's speech engine did not start, so the voice says nothing, now or later: on
  /// Android, `TextToSpeech` reported a status other than `SUCCESS` as it started, or no engine is
  /// bound.
  ///
  /// iOS's synthesizer always starts.
  ///
  /// It is told once for the voice, and every later sentence settles as failed and tells nothing.
  static const SpeechExceptionKind engineUnavailable = SpeechExceptionKind._(
    'engineUnavailable',
  );

  /// The platform refused the audio a sentence is said in, and the sentence was said all the same,
  /// over other apps' audio, or unheard where the app may play none: on iOS the audio session
  /// refused to become active, as it does to an app in the background that declares no `audio`
  /// under `UIBackgroundModes` and while a call holds the audio; on Android the request for the
  /// audio focus was refused.
  ///
  /// It is told once for each refusal.
  static const SpeechExceptionKind audioRefused = SpeechExceptionKind._(
    'audioRefused',
  );
}
