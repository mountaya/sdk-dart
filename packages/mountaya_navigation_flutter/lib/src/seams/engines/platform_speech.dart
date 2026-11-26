import 'dart:async';

import 'package:flutter/services.dart';

import '../contracts/settled_sentence.dart';
import '../contracts/speech_exception.dart';
import '../contracts/speech_exception_kind.dart';
import '../contracts/speech_outcome.dart';
import '../pigeon/messages.g.dart';
import 'report_dropped_failure.dart';

/// The platform's speech, over the plugin's native side: `AVSpeechSynthesizer` on iOS and
/// `TextToSpeech` on Android, which say each sentence in turn and report what became of it.
///
/// It reads the platform and decides nothing: a sentence is the caller's words, in the voice of
/// the language the caller names, and where the device holds no voice for that language the
/// sentence is not said and settles as [SpeechOutcome.unavailable], so the caller chooses whether
/// to say it in another. While it speaks the native side takes the audio as a voice prompt, other
/// apps' audio lowered and spoken audio such as a podcast interrupted, and lets it go half a
/// second after the last sentence ends. Android's speech engine starts in a service of its own; a
/// sentence said before it has started waits for it.
///
/// It holds no state a reader reads, only the sentences waiting to settle, so it is not an
/// engine with a state: each sentence's outcome is the [Future] [say] returns and an event on
/// [outcomes]. The app that made it closes it, which shuts the platform's speech engine down.
///
/// Each failure of the platform's speech is told to `onError` as a [SpeechException]. Where the
/// platform refuses the audio a sentence is to be said in, iOS's audio session, which it refuses
/// an app in the background that declares no `audio` background mode and refuses while a call
/// holds the audio, or Android's audio focus, the native side says the sentence all the same, over
/// other apps' audio or unheard, and tells the refusal with the sentence's outcome, told as
/// [SpeechExceptionKind.audioRefused] before the sentence settles. Where the platform's speech engine
/// did not start, which Android's reports as it starts, [prepare] and every sentence said after
/// answer so, and it is told once, as [SpeechExceptionKind.engineUnavailable]. With no `onError`, each is
/// dropped, and a debug build writes it to the console once.
final class PlatformSpeech {
  /// Creates the speech over the plugin's native side, telling [onError] each failure of the
  /// platform's speech.
  ///
  /// Nothing starts until [prepare] or the first [say].
  PlatformSpeech({this._onError}) : _api = SpeechHostApi();

  final SpeechHostApi _api;
  final void Function(Object error)? _onError;
  final StreamController<SettledSentence> _outcomes =
      StreamController<SettledSentence>.broadcast();
  final Set<_Pending> _pending = {};
  bool _closed = false;

  /// Whether the engine's failure to start was told, which is told once.
  bool _isUnavailableTold = false;

  /// Each sentence as it settles, with what became of it, in the order they settle.
  ///
  /// It ends with [close].
  Stream<SettledSentence> get outcomes => _outcomes.stream;

  /// Whether [close] was called.
  bool get isClosed => _closed;

  /// Starts the platform's speech engine ahead of the first sentence, so the first is not held
  /// while it starts, and completes once the engine reports whether it started.
  ///
  /// A failure to start is told once, as [SpeechExceptionKind.engineUnavailable], and each sentence
  /// said after settles as [SpeechOutcome.failed].
  Future<void> prepare() async {
    _ensureOpen('prepare');
    final SpeechStartMessage start;
    try {
      start = await _api.prepare();
    } on PlatformException {
      // A channel that fails says nothing: each sentence said after settles as failed.
      return;
    }
    if (!start.isStarted && !_closed) _unavailable(start.detail);
  }

  /// Says [text] after anything said before it, in the voice of [language], a BCP 47 tag such as
  /// `fr-FR`, or in the platform's own voice where [language] is null, completing with what
  /// became of it once it settles.
  ///
  /// It never completes with an error: a failure of the channel or of the platform's engine
  /// settles as [SpeechOutcome.failed]. A refusal of the sentence's audio is told to the
  /// `onError` the speech was made with, and the sentence settles as it was said. An empty [text]
  /// is refused with an [ArgumentError], since a sentence says something, and a [say] after
  /// [close] throws a [StateError].
  Future<SpeechOutcome> say(String text, String? language) {
    _ensureOpen('say');
    if (text.isEmpty) {
      throw ArgumentError.value(
        text,
        'text',
        'is empty: a sentence says something',
      );
    }
    final pending = _Pending(text, language);
    _pending.add(pending);
    unawaited(
      _api
          .say(text, language)
          .then(
            (answer) => _answered(pending, answer),
            onError: (Object _) => _settle(pending, SpeechOutcome.failed),
          ),
    );
    return pending.settled.future;
  }

  /// Stops what is being said and drops what waits to be, each settling as
  /// [SpeechOutcome.interrupted].
  ///
  /// A hush after [close] does nothing.
  Future<void> hush() async {
    if (_closed) return;
    try {
      await _api.hush();
    } on PlatformException {
      // A channel that fails says nothing either.
    }
  }

  /// Hushes, then shuts the platform's speech engine down: every sentence still waiting settles as
  /// [SpeechOutcome.interrupted], and [outcomes] ends once it has told them.
  ///
  /// Closing twice does nothing more.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _api.close();
    } on PlatformException {
      // A channel that fails says nothing more either.
    }
    for (final pending in _pending.toList()) {
      _settle(pending, SpeechOutcome.interrupted);
    }
    await _outcomes.close();
  }

  /// Tells the failure [answer] carries, where the speech is open and [pending] still waits: a
  /// refusal of its audio each time, and an engine that did not start once.
  ///
  /// Then settles [pending] as [answer] says, whatever the `onError` it told throws, which reaches
  /// the zone the sentence was said in.
  void _answered(_Pending pending, SpeechAnswerMessage answer) {
    try {
      if (!_closed && _pending.contains(pending)) {
        switch (answer.failure) {
          case SpeechFailureMessage.audioRefused:
            _tell(
              SpeechException(
                SpeechExceptionKind.audioRefused,
                detail: answer.detail,
              ),
            );
          case SpeechFailureMessage.engineUnavailable:
            _unavailable(answer.detail);
          case null:
            break;
        }
      }
    } finally {
      _settle(pending, _outcomeOf(answer.outcome));
    }
  }

  /// Tells, once, that the platform's speech engine did not start, with what the platform said,
  /// [detail].
  void _unavailable(String? detail) {
    if (_isUnavailableTold) return;
    _isUnavailableTold = true;
    _tell(
      SpeechException(SpeechExceptionKind.engineUnavailable, detail: detail),
    );
  }

  /// Tells [failure] to `onError`, or drops it where there is none, written once in a debug build.
  void _tell(SpeechException failure) {
    final told = _onError;
    if (told == null) {
      reportDroppedFailure('SpeechNavigationVoice', failure);
    } else {
      told(failure);
    }
  }

  void _settle(_Pending pending, SpeechOutcome outcome) {
    if (!_pending.remove(pending)) return;
    pending.settled.complete(outcome);
    if (_outcomes.isClosed) return;
    _outcomes.add(
      SettledSentence(
        text: pending.text,
        language: pending.language,
        outcome: outcome,
      ),
    );
  }

  void _ensureOpen(String command) {
    if (_closed) throw StateError('PlatformSpeech.$command after close');
  }
}

/// A sentence handed to the native side, and the outcome it is owed.
final class _Pending {
  _Pending(this.text, this.language);

  final String text;
  final String? language;
  final Completer<SpeechOutcome> settled = Completer<SpeechOutcome>();
}

SpeechOutcome _outcomeOf(SpeechOutcomeMessage message) => switch (message) {
  SpeechOutcomeMessage.spoken => SpeechOutcome.spoken,
  SpeechOutcomeMessage.interrupted => SpeechOutcome.interrupted,
  SpeechOutcomeMessage.unavailable => SpeechOutcome.unavailable,
  SpeechOutcomeMessage.failed => SpeechOutcome.failed,
};
