/// What became of a sentence handed to the platform's speech.
enum SpeechOutcome {
  /// A sentence said to its end.
  spoken,

  /// A sentence stopped, or dropped before its turn: by a hush, a close, or another app or
  /// the system taking the audio.
  interrupted,

  /// A sentence not said, since the device holds no voice for its language.
  ///
  /// The caller chooses whether to say it in another.
  unavailable,

  /// A sentence not said, since the platform's speech engine could not start or could not say
  /// it.
  failed,
}
