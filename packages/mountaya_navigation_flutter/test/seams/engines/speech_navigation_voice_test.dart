import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';
import 'package:mountaya_navigation_flutter/src/seams/pigeon/messages.g.dart';

const _prefix = 'dev.flutter.pigeon.mountaya_navigation_flutter.SpeechHostApi';
const _methods = ['prepare', 'say', 'hush', 'close'];

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// One sentence the native speech was handed, and the outcome the test settles it with.
typedef _Sentence = ({
  String text,
  String? language,
  Completer<SpeechOutcomeMessage> settled,
});

/// The native speech as a test plays it: each sentence it was handed, settled when the test says,
/// and every command it was asked.
///
/// Where [audioRefusal] is set as a sentence is handed over, the sentence's answer carries it, as
/// iOS's does where it refuses the audio session.
final class _NativeSpeech {
  _NativeSpeech() {
    _answer('prepare', (_) async => SpeechStartMessage(isStarted: true));
    _answer('say', (arguments) {
      final text = arguments?[0];
      final language = arguments?[1];
      if (text is! String || language is! String?) {
        throw StateError('no sentence: $arguments');
      }
      final settled = Completer<SpeechOutcomeMessage>();
      said.add((text: text, language: language, settled: settled));
      final refusal = audioRefusal;
      return settled.future.then(
        (outcome) => SpeechAnswerMessage(
          outcome: outcome,
          failure: refusal == null ? null : SpeechFailureMessage.audioRefused,
          detail: refusal,
        ),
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

  final List<_Sentence> said = [];
  final List<String> log = [];

  /// What the platform says as it refuses the audio of each sentence handed over next, or `null`
  /// where it takes it.
  String? audioRefusal;

  /// Each sentence handed over, as its text and the voice it was to be said in.
  List<(String, String?)> get handed => [
    for (final sentence in said) (sentence.text, sentence.language),
  ];

  /// Settles the last sentence handed over as [outcome].
  void settle(SpeechOutcomeMessage outcome) =>
      said.last.settled.complete(outcome);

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

NavigationInstruction _instruction(
  rest_schema.ManeuverType maneuver, [
  String? name,
]) => stepInstruction(
  NavigationStep(fromIndex: 0, toIndex: 1, maneuver: maneuver, name: name),
);

final NavigationInstruction _turnLeft = _instruction(
  rest_schema.ManeuverType.turnLeft,
  'Sentier',
);

final NavigationInstruction _arrive = _instruction(
  rest_schema.ManeuverType.goal,
);

/// The host's French words for each instruction.
String _french(NavigationInstruction instruction) => switch (instruction.key) {
  NavigationInstructionKey.turnLeft =>
    'Tournez à gauche sur ${instruction.name}',
  NavigationInstructionKey.goalPlain => 'Vous êtes arrivé',
  _ => '',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(_NativeSpeech.clear);

  test('each instruction is worded by the host and said in its language, and '
      'one it has no words for is not said', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');

    voice
      ..say(_instruction(rest_schema.ManeuverType.depart))
      ..say(_turnLeft);
    await _settle();

    expect(native.handed, [('Tournez à gauche sur Sentier', 'fr-FR')]);
    await voice.close();
  });

  test(
    'an instruction the host\'s words answer null for is not said',
    () async {
      final native = _NativeSpeech();
      final voice = SpeechNavigationVoice(
        words: (instruction) => switch (instruction.key) {
          NavigationInstructionKey.goalPlain => 'Vous êtes arrivé',
          _ => null,
        },
        language: 'fr-FR',
      );

      voice
        ..say(_turnLeft)
        ..say(_arrive);
      await _settle();

      expect(native.handed, [('Vous êtes arrivé', 'fr-FR')]);
      await voice.close();
    },
  );

  test('a language the device holds no voice for falls back on the fallback '
      'language, then on the platform\'s own voice', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(
      words: _french,
      language: 'fr-CH',
      fallbackLanguage: 'fr-FR',
    );

    voice.say(_turnLeft);
    await _settle();
    native.settle(SpeechOutcomeMessage.unavailable);
    await _settle();
    native.settle(SpeechOutcomeMessage.unavailable);
    await _settle();
    native.settle(SpeechOutcomeMessage.spoken);
    await _settle();

    expect(native.handed, [
      ('Tournez à gauche sur Sentier', 'fr-CH'),
      ('Tournez à gauche sur Sentier', 'fr-FR'),
      ('Tournez à gauche sur Sentier', null),
    ]);
    await voice.close();
  });

  test('a sentence said in its language, or one that failed, is not said '
      'again', () async {
    for (final outcome in [
      SpeechOutcomeMessage.spoken,
      SpeechOutcomeMessage.interrupted,
      SpeechOutcomeMessage.failed,
    ]) {
      final native = _NativeSpeech();
      final voice = SpeechNavigationVoice(
        words: _french,
        language: 'fr-CH',
        fallbackLanguage: 'fr-FR',
      );

      voice.say(_turnLeft);
      await _settle();
      native.settle(outcome);
      await _settle();

      expect(native.handed, [
        ('Tournez à gauche sur Sentier', 'fr-CH'),
      ], reason: outcome.name);
      await voice.close();
      _NativeSpeech.clear();
    }
  });

  test('with no fallback, or one that is the language, the platform\'s own '
      'voice is tried next', () async {
    for (final fallback in [null, 'fr-FR']) {
      final native = _NativeSpeech();
      final voice = SpeechNavigationVoice(
        words: _french,
        language: 'fr-FR',
        fallbackLanguage: fallback,
      );

      voice.say(_arrive);
      await _settle();
      native.settle(SpeechOutcomeMessage.unavailable);
      await _settle();
      native.settle(SpeechOutcomeMessage.unavailable);
      await _settle();

      expect(native.handed, [
        ('Vous êtes arrivé', 'fr-FR'),
        ('Vous êtes arrivé', null),
      ], reason: 'fallback $fallback');
      await voice.close();
      _NativeSpeech.clear();
    }
  });

  test('a fallback that is the language itself is not tried again: the '
      'platform\'s own voice follows the language', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(
      words: _french,
      language: 'fr-FR',
      fallbackLanguage: 'fr-FR',
    );

    voice.say(_arrive);
    await _settle();
    native.settle(SpeechOutcomeMessage.unavailable);
    await _settle();
    native.settle(SpeechOutcomeMessage.spoken);
    await _settle();

    expect(native.handed, [
      ('Vous êtes arrivé', 'fr-FR'),
      ('Vous êtes arrivé', null),
    ]);
    await voice.close();
  });

  test('each sentence is handed over once the one before it settles, so they '
      'are said in order, a fallback included', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(
      words: _french,
      language: 'fr-CH',
      fallbackLanguage: 'fr-FR',
    );

    voice
      ..say(_turnLeft)
      ..say(_arrive);
    await _settle();
    expect(native.handed, [('Tournez à gauche sur Sentier', 'fr-CH')]);

    native.settle(SpeechOutcomeMessage.unavailable);
    await _settle();
    native.settle(SpeechOutcomeMessage.spoken);
    await _settle();
    native.settle(SpeechOutcomeMessage.spoken);
    await _settle();

    expect(native.handed, [
      ('Tournez à gauche sur Sentier', 'fr-CH'),
      ('Tournez à gauche sur Sentier', 'fr-FR'),
      ('Vous êtes arrivé', 'fr-CH'),
    ]);
    await voice.close();
  });

  test('a hush stops what is said and drops what waits, and a sentence said '
      'after it is said', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');

    voice
      ..say(_turnLeft)
      ..say(_arrive);
    await _settle();
    voice.hush();
    await _settle();

    expect(native.log, ['say', 'hush']);
    expect(native.handed, hasLength(1));

    voice.say(_arrive);
    await _settle();
    expect(native.handed.last, ('Vous êtes arrivé', 'fr-FR'));
    await voice.close();
  });

  test(
    'a sentence a hush finds unavailable is tried in no other voice',
    () async {
      final native = _NativeSpeech();
      final voice = SpeechNavigationVoice(
        words: _french,
        language: 'fr-CH',
        fallbackLanguage: 'fr-FR',
      );

      voice.say(_turnLeft);
      await _settle();
      // The sentence is found unavailable as the hush is asked, before the
      // voice reads what became of it.
      native.settle(SpeechOutcomeMessage.unavailable);
      voice.hush();
      await _settle();

      expect(native.handed, [('Tournez à gauche sur Sentier', 'fr-CH')]);
      await voice.close();
    },
  );

  test('a refusal of the audio is told to onError, and the sentence it was '
      'said in is not said again', () async {
    final native = _NativeSpeech()
      ..audioRefusal =
          'NSOSStatusErrorDomain 561017449: The operation couldn’t be '
          'completed.';
    final told = <Object>[];
    final voice = SpeechNavigationVoice(
      words: _french,
      language: 'fr-FR',
      onError: told.add,
    );

    voice.say(_turnLeft);
    await _settle();
    native.settle(SpeechOutcomeMessage.spoken);
    await _settle();

    expect(told, [
      isA<SpeechException>()
          .having(
            (error) => error.kind,
            'kind',
            SpeechExceptionKind.audioRefused,
          )
          .having((error) => error.detail, 'detail', contains('561017449'))
          .having(
            (error) => error.message,
            'message',
            contains('UIBackgroundModes'),
          ),
    ]);
    expect(native.handed, [('Tournez à gauche sur Sentier', 'fr-FR')]);
    await voice.close();
  });

  test('with no onError, a refusal of the audio is dropped', () async {
    final native = _NativeSpeech()..audioRefusal = 'refused';
    final uncaught = <Object>[];
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');

    await runZonedGuarded(() async {
      voice.say(_turnLeft);
      await _settle();
      native.settle(SpeechOutcomeMessage.spoken);
      await _settle();
    }, (error, stackTrace) => uncaught.add(error));

    expect(uncaught, isEmpty);
    await voice.close();
  });

  test('the speech engine is prepared ahead of the first sentence', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');

    await voice.prepare();

    expect(native.log, ['prepare']);
    await voice.close();
  });

  test('a close shuts the speech engine down, and nothing is said or hushed '
      'after it', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');

    voice.say(_turnLeft);
    await _settle();
    await voice.close();
    await voice.close();
    voice
      ..say(_arrive)
      ..hush();
    await _settle();

    expect(native.log, ['say', 'close']);
    expect(native.handed, hasLength(1));
    await expectLater(voice.prepare(), throwsStateError);
  });

  test('it is the voice a navigation says each maneuver through', () async {
    final native = _NativeSpeech();
    final voice = SpeechNavigationVoice(words: _french, language: 'fr-FR');
    final device = DeviceNavigationEngine<String>(
      route: (request, signal) async => const NavigationRoute(
        line: [
          [0, 0],
          [0.01, 0],
          [0.01, 0.01],
        ],
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 1,
            maneuver: rest_schema.ManeuverType.depart,
          ),
          NavigationStep(
            fromIndex: 1,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.turnLeft,
            name: 'Sentier',
          ),
          NavigationStep(
            fromIndex: 2,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.goal,
          ),
        ],
      ),
      voice: voice,
    );

    device.start('summit');
    await _settle();
    device.setPosition([0.01 - 30 / metersPerDegreeMeanSphere, 0]);
    await _settle();

    expect(native.handed, [('Tournez à gauche sur Sentier', 'fr-FR')]);
    expect(native.log, ['hush', 'say']);
    device.close();
    await voice.close();
  });
}
