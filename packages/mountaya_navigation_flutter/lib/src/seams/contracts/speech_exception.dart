import 'package:meta/meta.dart';

import 'speech_exception_kind.dart';

/// A failure of the platform's speech, which `SpeechNavigationVoice` tells its `onError` alone,
/// and drops where it was given none: its engine did not start, or the platform refused the audio
/// a sentence is said in.
///
/// A caller reads [kind]; the [message] is written for a developer reading a log, and ends on what
/// to do. The kinds are those all three SDKs name, `sdk-kotlin`'s `SpeechException.Kind` and
/// `sdk-swift`'s `SpeechError.Kind`.
///
/// ```dart
/// final voice = SpeechNavigationVoice(
///   words: (instruction) => myStrings.sentenceFor(instruction),
///   language: 'en-GB',
///   onError: (error) {
///     if (error case SpeechException(kind: SpeechExceptionKind.engineUnavailable)) {
///       showSilentNavigationBanner();
///     }
///   },
/// );
/// ```
@immutable
final class SpeechException implements Exception {
  /// A failure of [kind], with what the platform said of it, [detail], where it said anything.
  const SpeechException(this.kind, {this.detail});

  /// Which failure it is.
  final SpeechExceptionKind kind;

  /// What the platform said of the failure, or `null` where it said nothing: on iOS what the audio
  /// session threw, and on Android the status the speech engine started with or the audio focus
  /// answered.
  final String? detail;

  /// What happened and what to do, for a developer reading a log.
  String get message => switch (kind) {
    SpeechExceptionKind.engineUnavailable =>
      "The platform's text-to-speech engine did not start, so nothing is said"
          '${detail == null ? '' : ' ($detail)'}; install or enable a speech engine in '
          "the system's settings, or speak through a NavigationVoice of the app's own.",
    SpeechExceptionKind.audioRefused =>
      'The platform refused the audio a sentence is said in, and the sentence was said '
          "over other apps' audio, or unheard"
          '${detail == null ? '' : ' ($detail)'}; an app that says each maneuver with the '
          'screen off declares `audio` under UIBackgroundModes on iOS.',
    _ => "The platform's speech failed ($kind).",
  };

  @override
  bool operator ==(Object other) =>
      other is SpeechException && other.kind == kind && other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);

  @override
  String toString() => 'SpeechException($kind): $message';
}
