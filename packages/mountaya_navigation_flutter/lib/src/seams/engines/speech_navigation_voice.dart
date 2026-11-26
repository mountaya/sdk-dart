import 'dart:async';

import 'package:mountaya_geo/mountaya_geo.dart' show NavigationInstruction;

import '../contracts/navigation_voice.dart';
import '../contracts/speech_outcome.dart';
import 'platform_speech.dart';

/// The voice that says each maneuver through the platform's speech, `AVSpeechSynthesizer` on iOS
/// and `TextToSpeech` on Android, in the host's words and in the language it names, lowering the
/// audio other apps play while it speaks and interrupting spoken audio such as a podcast.
///
/// [words] turns an instruction, a copy key and its arguments, into the sentence said, from the
/// host's own strings: an instruction it answers `null` or an empty sentence for is not said, as in
/// both native SDKs. The language a voice is made with is a BCP 47 tag naming the voice, `fr-FR`,
/// always the host's and never a platform's default, and every voice names one, as in both native
/// SDKs. Where the device holds no voice for it, the sentence is said in the fallback language the
/// voice was made with, and where it holds none for that either, in the platform's own voice: the
/// native side looks the voice up and says what it found, and this voice chooses what to try next.
///
/// Each sentence is handed to the platform once the one before it is settled, so the sentences are
/// said in the order the navigation says them, a fallback included. A hush stops what is said and
/// drops what waits, a fallback not yet tried among them.
///
/// The platform's speech engine starts with the first sentence, or ahead of it with [prepare]. The
/// app that made the voice closes it, which shuts the platform's speech engine down: the engine it
/// is handed to closes nothing it was given.
///
/// Each failure of the platform's speech is told to the `onError` it was made with as a
/// `SpeechException`, its `kind` a
/// `SpeechExceptionKind`, with what the platform said in its `detail`. Where the platform's speech engine
/// did not start, which Android's reports as it starts, `SpeechExceptionKind.engineUnavailable` is told
/// once, as [prepare] or the first sentence learns it, and every later sentence settles as failed
/// and tells nothing. Where the platform refuses the audio a sentence is to be said in, the
/// sentence is said all the same, over other apps' audio, and `SpeechExceptionKind.audioRefused` is told
/// once for each refusal: iOS refuses its audio session to an app in the background that declares
/// no `audio` under `UIBackgroundModes`, where the sentence is not heard, and while a call holds
/// the audio, and Android refuses its audio focus while a call holds it. A navigation that says
/// each maneuver with the screen off declares `audio` beside `location`, which
/// `DeviceLocationSource(backgroundUpdates: true)` checks as it starts. With no `onError`, each
/// failure is dropped, and a debug build writes it to the console once.
final class SpeechNavigationVoice implements NavigationVoice {
  /// Creates a voice that says each maneuver in the words [words] gives, in [language], the BCP 47
  /// tag of the voice each sentence is said in first, falling back on [fallbackLanguage], the tag
  /// of the voice a sentence is said in where the device holds none for [language], and then on the
  /// platform's own voice, and telling [onError] each failure of the platform's speech, a
  /// `SpeechException`: an engine that did not start, once, and each refusal of the audio a
  /// sentence is said in, before the sentence settles.
  ///
  /// With no [fallbackLanguage] a sentence falls back on the platform's own voice at once, and with
  /// no [onError] each failure is dropped, written to the console once in a debug build.
  SpeechNavigationVoice({
    required this._words,
    required this._language,
    this._fallbackLanguage,
    void Function(Object error)? onError,
  }) : _speech = PlatformSpeech(onError: onError);

  final String _language;
  final String? _fallbackLanguage;
  final String? Function(NavigationInstruction instruction) _words;
  final PlatformSpeech _speech;

  /// The sentences handed on so far, each waiting for the one before it to settle.
  Future<void> _said = Future<void>.value();

  /// The number of the hush that came last, so a sentence waiting since an earlier one is dropped.
  int _hushes = 0;

  bool _closed = false;

  /// The voices a sentence is tried in, in order, the platform's own last.
  List<String?> get _voices => [
    _language,
    if (_fallbackLanguage case final second? when second != _language) second,
    null,
  ];

  /// Starts the platform's speech engine ahead of the first sentence, so the first is not held
  /// while it starts, and completes once the engine reports whether it started, an engine that did
  /// not telling the voice's `onError` so.
  ///
  /// It throws a [StateError] after [close].
  Future<void> prepare() => _speech.prepare();

  /// Says the host's sentence for [instruction], after anything said before it, and nothing where
  /// the host's words answer `null` or an empty sentence for it.
  ///
  /// After [close] it does nothing.
  @override
  void say(NavigationInstruction instruction) {
    if (_closed) return;
    final text = _words(instruction);
    if (text == null || text.isEmpty) return;
    final hush = _hushes;
    _said = _said.then((_) => _speak(text, hush));
  }

  /// Stops what is being said, and drops what waits to be.
  ///
  /// After [close] it does nothing.
  @override
  void hush() {
    if (_closed) return;
    _hushes += 1;
    unawaited(_speech.hush());
  }

  /// Drops what waits to be said and shuts the platform's speech engine down.
  ///
  /// Nothing is said after. Closing twice does nothing more.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _hushes += 1;
    await _speech.close();
  }

  /// Says [text] in the first voice the device holds of [_voices], unless a hush or a close came
  /// after hush number [hush].
  Future<void> _speak(String text, int hush) async {
    for (final voice in _voices) {
      if (_closed || hush != _hushes) return;
      final outcome = await _speech.say(text, voice);
      if (outcome != SpeechOutcome.unavailable) return;
    }
  }
}
