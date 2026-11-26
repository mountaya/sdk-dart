import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart'
    show SpeechException, SpeechExceptionKind;
import 'package:mountaya_navigation_flutter/src/seams/contracts/settled_sentence.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/speech_outcome.dart';
import 'package:mountaya_navigation_flutter/src/seams/engines/platform_speech.dart';
import 'package:mountaya_navigation_flutter/src/seams/pigeon/messages.g.dart';

const _prefix = 'dev.flutter.pigeon.mountaya_navigation_flutter.SpeechHostApi';
const _methods = ['prepare', 'say', 'hush', 'close'];

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The native speech as a test plays it: each sentence it was handed, settled when the test says,
/// and every command it was asked.
///
/// Where [audioRefusal] is set as a sentence is handed over, the sentence's answer carries it, as
/// iOS's does where it refuses the audio session, and where [isStarted] is false the engine did not
/// start, as Android's may not: `prepare` answers so, and so does every sentence's answer.
final class _NativeSpeech {
  _NativeSpeech() {
    _answer(
      'prepare',
      (_) async => SpeechStartMessage(
        isStarted: isStarted,
        detail: isStarted ? null : 'TextToSpeech status -1',
      ),
    );
    _answer('say', (arguments) {
      final text = arguments?[0];
      final language = arguments?[1];
      if (text is! String || language is! String?) {
        throw StateError('no sentence: $arguments');
      }
      final settled = Completer<SpeechOutcomeMessage>();
      said.add((text: text, language: language, settled: settled));
      final refusal = audioRefusal;
      final started = isStarted;
      return settled.future.then(
        (outcome) => switch ((started, refusal)) {
          (false, _) => SpeechAnswerMessage(
            outcome: outcome,
            failure: SpeechFailureMessage.engineUnavailable,
            detail: 'TextToSpeech status -1',
          ),
          (true, final refusal?) => SpeechAnswerMessage(
            outcome: outcome,
            failure: SpeechFailureMessage.audioRefused,
            detail: refusal,
          ),
          (true, null) => SpeechAnswerMessage(outcome: outcome),
        },
      );
    });
    _answer('hush', (_) async {
      for (final sentence in said) {
        if (!sentence.settled.isCompleted) {
          sentence.settled.complete(SpeechOutcomeMessage.interrupted);
        }
      }
      return null;
    });
    _answer('close', (_) async => null);
  }

  final List<
    ({String text, String? language, Completer<SpeechOutcomeMessage> settled})
  >
  said = [];
  final List<String> log = [];

  /// What the platform says as it refuses the audio of each sentence handed over next, or `null`
  /// where it takes it.
  String? audioRefusal;

  /// Whether the platform's speech engine started.
  bool isStarted = true;

  void _answer(
    String method,
    Future<Object?> Function(List<Object?>? arguments) answer,
  ) {
    _messenger.setMockDecodedMessageHandler<Object?>(
      BasicMessageChannel<Object?>(
        '$_prefix.$method',
        SpeechHostApi.pigeonChannelCodec,
      ),
      (message) async {
        log.add(method);
        return <Object?>[await answer(message as List<Object?>?)];
      },
    );
  }

  static void clear() {
    for (final method in _methods) {
      _messenger.setMockMessageHandler('$_prefix.$method', null);
    }
  }
}

/// Lets every message in flight arrive.
Future<void> _settle() async {
  for (var turn = 0; turn < 10; turn += 1) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(_NativeSpeech.clear);

  group('a sentence', () {
    test('is handed over with its language and settles as said', () async {
      final native = _NativeSpeech();
      final speech = PlatformSpeech();
      final reported = <SettledSentence>[];
      final listening = speech.outcomes.listen(reported.add);
      addTearDown(listening.cancel);

      final outcome = speech.say('Turn left', 'en-GB');
      await _settle();
      expect(native.said.single.text, 'Turn left');
      expect(native.said.single.language, 'en-GB');

      native.said.single.settled.complete(SpeechOutcomeMessage.spoken);
      expect(await outcome, SpeechOutcome.spoken);
      await _settle();
      expect(reported, [
        const SettledSentence(
          text: 'Turn left',
          language: 'en-GB',
          outcome: SpeechOutcome.spoken,
        ),
      ]);
      await speech.close();
    });

    test(
      'of no language is handed over for the platform\'s own voice',
      () async {
        final native = _NativeSpeech();
        final speech = PlatformSpeech();

        final outcome = speech.say('Tournez à gauche', null);
        await _settle();
        native.said.single.settled.complete(SpeechOutcomeMessage.spoken);

        expect(await outcome, SpeechOutcome.spoken);
        expect(native.said.single.language, isNull);
        await speech.close();
      },
    );

    const outcomes = {
      SpeechOutcomeMessage.spoken: SpeechOutcome.spoken,
      SpeechOutcomeMessage.interrupted: SpeechOutcome.interrupted,
      SpeechOutcomeMessage.unavailable: SpeechOutcome.unavailable,
      SpeechOutcomeMessage.failed: SpeechOutcome.failed,
    };
    for (final MapEntry(key: message, value: expected) in outcomes.entries) {
      test('settled as ${message.name} reads as ${expected.name}', () async {
        final native = _NativeSpeech();
        final speech = PlatformSpeech();

        final outcome = speech.say('Arrive', 'fr-FR');
        await _settle();
        native.said.single.settled.complete(message);

        expect(await outcome, expected);
        await speech.close();
      });
    }

    test('settles as failed where no native side answers', () async {
      final speech = PlatformSpeech();

      expect(await speech.say('Turn right', 'en-GB'), SpeechOutcome.failed);
      await speech.close();
    });

    test('that is empty is refused', () async {
      _NativeSpeech();
      final speech = PlatformSpeech();

      expect(() => speech.say('', 'en-GB'), throwsArgumentError);
      await speech.close();
    });

    test('settles in order of its outcome on the stream', () async {
      final native = _NativeSpeech();
      final speech = PlatformSpeech();
      final reported = <String>[];
      final listening = speech.outcomes.listen(
        (sentence) => reported.add(sentence.text),
      );
      addTearDown(listening.cancel);

      final first = speech.say('First', 'en-GB');
      final second = speech.say('Second', 'en-GB');
      await _settle();
      native.said[1].settled.complete(SpeechOutcomeMessage.unavailable);
      native.said[0].settled.complete(SpeechOutcomeMessage.spoken);

      expect(await first, SpeechOutcome.spoken);
      expect(await second, SpeechOutcome.unavailable);
      await _settle();
      expect(reported, ['Second', 'First']);
      await speech.close();
    });
  });

  group('a refusal of the audio', () {
    const refusal =
        'NSOSStatusErrorDomain 561017449: The operation couldn’t be completed.';

    test('is told to onError before the sentence settles as it was '
        'said', () async {
      final native = _NativeSpeech()..audioRefusal = refusal;
      final heard = <String>[];
      final told = <Object>[];
      final speech = PlatformSpeech(
        onError: (error) {
          told.add(error);
          heard.add('told');
        },
      );
      final listening = speech.outcomes.listen(
        (sentence) => heard.add('settled'),
      );
      addTearDown(listening.cancel);

      final outcome = speech.say('Turn left', 'en-GB');
      await _settle();
      native.said.single.settled.complete(SpeechOutcomeMessage.spoken);

      expect(await outcome, SpeechOutcome.spoken);
      await _settle();
      expect(told, [
        const SpeechException(
          SpeechExceptionKind.audioRefused,
          detail: refusal,
        ),
      ]);
      expect(heard, ['told', 'settled']);
      await speech.close();
    });

    test(
      'is told for each sentence it refuses, and for none it takes',
      () async {
        final native = _NativeSpeech()..audioRefusal = refusal;
        final told = <Object>[];
        final speech = PlatformSpeech(onError: told.add);

        final refused = speech.say('Turn left', 'en-GB');
        await _settle();
        native.audioRefusal = null;
        final taken = speech.say('Turn right', 'en-GB');
        await _settle();
        native.said[0].settled.complete(SpeechOutcomeMessage.spoken);
        native.said[1].settled.complete(SpeechOutcomeMessage.spoken);
        await refused;
        await taken;

        expect(told, hasLength(1));
        await speech.close();
      },
    );

    test('with no onError is dropped, and the sentence settles', () async {
      final native = _NativeSpeech()..audioRefusal = refusal;
      final uncaught = <Object>[];
      final speech = PlatformSpeech();

      await runZonedGuarded(() async {
        final outcome = speech.say('Turn left', 'en-GB');
        await _settle();
        native.said.single.settled.complete(SpeechOutcomeMessage.spoken);
        expect(await outcome, SpeechOutcome.spoken);
        await _settle();
      }, (error, stackTrace) => uncaught.add(error));

      expect(uncaught, isEmpty);
      await speech.close();
    });

    test('settles the sentence where onError throws, the throw reaching the '
        'zone', () async {
      final native = _NativeSpeech()..audioRefusal = refusal;
      final uncaught = <Object>[];
      final speech = PlatformSpeech(
        onError: (error) => throw StateError('the host failed'),
      );

      await runZonedGuarded(() async {
        final outcome = speech.say('Turn left', 'en-GB');
        await _settle();
        native.said.single.settled.complete(SpeechOutcomeMessage.spoken);
        expect(await outcome, SpeechOutcome.spoken);
        await _settle();
      }, (error, stackTrace) => uncaught.add(error));

      expect(uncaught, [isA<StateError>()]);
      await speech.close();
    });

    test('answered after a close is told to no one', () async {
      final native = _NativeSpeech()..audioRefusal = refusal;
      final told = <Object>[];
      final speech = PlatformSpeech(onError: told.add);

      final outcome = speech.say('Turn left', 'en-GB');
      await _settle();
      await speech.close();
      native.said.single.settled.complete(SpeechOutcomeMessage.interrupted);
      await _settle();

      expect(await outcome, SpeechOutcome.interrupted);
      expect(told, isEmpty);
    });
  });

  group('an engine that did not start', () {
    test('is told once, as prepare learns it, and every sentence after '
        'settles as failed telling nothing', () async {
      final native = _NativeSpeech()..isStarted = false;
      final told = <Object>[];
      final speech = PlatformSpeech(onError: told.add);

      await speech.prepare();
      expect(told, [
        const SpeechException(
          SpeechExceptionKind.engineUnavailable,
          detail: 'TextToSpeech status -1',
        ),
      ]);

      final first = speech.say('Turn left', 'en-GB');
      final second = speech.say('Turn right', 'en-GB');
      await _settle();
      for (final sentence in native.said) {
        sentence.settled.complete(SpeechOutcomeMessage.failed);
      }
      expect(await first, SpeechOutcome.failed);
      expect(await second, SpeechOutcome.failed);
      await _settle();
      expect(told, hasLength(1));
      await speech.close();
    });

    test('is told once by the first sentence where nothing prepared it, and '
        'dropped with no onError', () async {
      final native = _NativeSpeech()..isStarted = false;
      final told = <Object>[];
      final speech = PlatformSpeech(onError: told.add);

      final first = speech.say('Turn left', 'en-GB');
      final second = speech.say('Turn right', 'en-GB');
      await _settle();
      for (final sentence in native.said) {
        sentence.settled.complete(SpeechOutcomeMessage.failed);
      }
      await first;
      await second;
      await _settle();
      expect(told, [
        isA<SpeechException>().having(
          (error) => error.kind,
          'kind',
          SpeechExceptionKind.engineUnavailable,
        ),
      ]);
      await speech.close();

      final uncaught = <Object>[];
      final unheard = PlatformSpeech();
      await runZonedGuarded(() async {
        final said = unheard.say('Turn left', 'en-GB');
        await _settle();
        native.said.last.settled.complete(SpeechOutcomeMessage.failed);
        expect(await said, SpeechOutcome.failed);
      }, (error, stackTrace) => uncaught.add(error));
      expect(uncaught, isEmpty);
      await unheard.close();
    });
  });

  group('the engine', () {
    test('is prepared ahead of the first sentence', () async {
      final native = _NativeSpeech();
      final speech = PlatformSpeech();

      await speech.prepare();

      expect(native.log, ['prepare']);
      await speech.close();
    });

    test('a hush settles what waits as interrupted', () async {
      final native = _NativeSpeech();
      final speech = PlatformSpeech();

      final outcome = speech.say('Continue', 'en-GB');
      await _settle();
      await speech.hush();

      expect(await outcome, SpeechOutcome.interrupted);
      expect(native.log, ['say', 'hush']);
      await speech.close();
    });

    test(
      'close shuts the engine down and settles what waits as interrupted',
      () async {
        final native = _NativeSpeech();
        final speech = PlatformSpeech();
        final reported = <SpeechOutcome>[];
        var done = false;
        final listening = speech.outcomes.listen(
          (sentence) => reported.add(sentence.outcome),
          onDone: () => done = true,
        );
        addTearDown(listening.cancel);

        final outcome = speech.say('Continue', 'en-GB');
        await _settle();
        await speech.close();

        expect(await outcome, SpeechOutcome.interrupted);
        expect(reported, [SpeechOutcome.interrupted]);
        expect(done, isTrue);
        expect(native.log, ['say', 'close']);
        expect(speech.isClosed, isTrue);
      },
    );

    test('refuses a sentence after close, and hushes nothing', () async {
      final native = _NativeSpeech();
      final speech = PlatformSpeech();

      await speech.close();
      await speech.close();
      await speech.hush();

      expect(() => speech.say('Late', 'en-GB'), throwsStateError);
      await expectLater(speech.prepare(), throwsStateError);
      expect(native.log, ['close']);
    });
  });
}
