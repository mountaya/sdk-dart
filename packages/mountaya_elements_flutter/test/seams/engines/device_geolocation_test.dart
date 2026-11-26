import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/seams/pigeon/messages.g.dart';

const _prefix =
    'dev.flutter.pigeon.mountaya_elements_flutter.GeolocationHostApi';
const _methods = [
  'readStanding',
  'lastReading',
  'requestReading',
  'cancelReading',
];

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The native geolocation as a test plays it: where the app stands, the fix the platform holds,
/// each fix asked for, settled when the test says, and every command it was asked.
final class _NativeGeolocation {
  _NativeGeolocation() {
    _answer('readStanding', (_) async => standing);
    _answer('lastReading', (_) async => held);
    _answer('requestReading', (_) {
      final answer = Completer<GeolocationAnswerMessage>();
      requests.add(answer);
      return answer.future;
    });
    _answer('cancelReading', (_) async {
      for (final request in requests) {
        if (!request.isCompleted) {
          request.complete(
            GeolocationAnswerMessage(
              outcome: GeolocationOutcomeMessage.unavailable,
            ),
          );
        }
      }
      return null;
    });
  }

  GeolocationStandingMessage standing = _standing(
    GeolocationAuthorizationMessage.whenInUse,
    GeolocationAccuracyMessage.full,
  );
  GeolocationReadingMessage? held;
  final List<Completer<GeolocationAnswerMessage>> requests = [];
  final List<String> log = [];

  void answer(GeolocationAnswerMessage answer) =>
      requests.last.complete(answer);

  void _answer(
    String method,
    Future<Object?> Function(List<Object?>? arguments) answer,
  ) {
    _messenger.setMockDecodedMessageHandler<Object?>(
      BasicMessageChannel<Object?>(
        '$_prefix.$method',
        GeolocationHostApi.pigeonChannelCodec,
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

GeolocationStandingMessage _standing(
  GeolocationAuthorizationMessage authorization,
  GeolocationAccuracyMessage accuracy,
) => GeolocationStandingMessage(
  authorization: authorization,
  accuracy: accuracy,
);

GeolocationReadingMessage _reading({
  double? accuracyMeters = 12,
  int ageMilliseconds = 0,
}) => GeolocationReadingMessage(
  longitude: 6.86,
  latitude: 45.83,
  accuracyMeters: accuracyMeters,
  ageMilliseconds: ageMilliseconds,
);

/// Lets every message in flight arrive.
Future<void> _settle() async {
  for (var turn = 0; turn < 10; turn += 1) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(_NativeGeolocation.clear);

  group('the permission', () {
    const cases = {
      (
        GeolocationAuthorizationMessage.notDetermined,
        GeolocationAccuracyMessage.full,
      ): GeolocationPermission.prompt,
      (
        GeolocationAuthorizationMessage.restricted,
        GeolocationAccuracyMessage.full,
      ): GeolocationPermission.denied,
      (GeolocationAuthorizationMessage.denied, GeolocationAccuracyMessage.full):
          GeolocationPermission.denied,
      (
        GeolocationAuthorizationMessage.whenInUse,
        GeolocationAccuracyMessage.full,
      ): GeolocationPermission.granted,
      (GeolocationAuthorizationMessage.always, GeolocationAccuracyMessage.full):
          GeolocationPermission.granted,
      (
        GeolocationAuthorizationMessage.whenInUse,
        GeolocationAccuracyMessage.reduced,
      ): GeolocationPermission.denied,
      (
        GeolocationAuthorizationMessage.always,
        GeolocationAccuracyMessage.reduced,
      ): GeolocationPermission.denied,
    };
    for (final MapEntry(key: (authorization, accuracy), value: expected)
        in cases.entries) {
      test(
        'of ${authorization.name} at ${accuracy.name} reads ${expected.name}',
        () async {
          final native = _NativeGeolocation()
            ..standing = _standing(authorization, accuracy);

          expect(await DeviceGeolocation().permission(), expected);
          expect(native.log, ['readStanding']);
        },
      );
    }

    test('reads unknown where no native side answers', () async {
      expect(
        await DeviceGeolocation().permission(),
        GeolocationPermission.unknown,
      );
    });
  });

  group('a fix', () {
    test('is refused as denied, without asking, where no permission is '
        'held at full accuracy', () async {
      for (final standing in [
        _standing(
          GeolocationAuthorizationMessage.notDetermined,
          GeolocationAccuracyMessage.full,
        ),
        _standing(
          GeolocationAuthorizationMessage.denied,
          GeolocationAccuracyMessage.full,
        ),
        _standing(
          GeolocationAuthorizationMessage.whenInUse,
          GeolocationAccuracyMessage.reduced,
        ),
      ]) {
        final native = _NativeGeolocation()..standing = standing;

        expect(
          await DeviceGeolocation().locate(),
          const GeolocationFix.refused(GeolocationRefusal.denied),
        );
        expect(native.log, ['readStanding']);
      }
    });

    test('the platform made in the last minute is answered at once', () async {
      final native = _NativeGeolocation()
        ..held = _reading(ageMilliseconds: locateMaxFixAge.inMilliseconds);

      expect(
        await DeviceGeolocation().locate(),
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ),
      );
      expect(native.log, ['readStanding', 'lastReading']);
    });

    test('the platform made over a minute ago is asked for again', () async {
      final native = _NativeGeolocation()
        ..held = _reading(ageMilliseconds: locateMaxFixAge.inMilliseconds + 1);

      final fix = DeviceGeolocation().locate();
      await _settle();
      native.answer(
        GeolocationAnswerMessage(
          outcome: GeolocationOutcomeMessage.located,
          reading: _reading(accuracyMeters: 30),
        ),
      );

      expect(
        await fix,
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 30,
        ),
      );
      expect(native.log, ['readStanding', 'lastReading', 'requestReading']);
    });

    test('held of no stated accuracy is asked for again', () async {
      final native = _NativeGeolocation()
        ..held = _reading(accuracyMeters: null);

      final fix = DeviceGeolocation().locate();
      await _settle();
      native.answer(
        GeolocationAnswerMessage(
          outcome: GeolocationOutcomeMessage.located,
          reading: _reading(),
        ),
      );

      expect(
        await fix,
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ),
      );
      expect(native.log, ['readStanding', 'lastReading', 'requestReading']);
    });

    test(
      'held, marked invalid by a negative accuracy, is asked for again',
      () async {
        final native = _NativeGeolocation()
          ..held = _reading(accuracyMeters: -1);

        final fix = DeviceGeolocation().locate();
        await _settle();
        native.answer(
          GeolocationAnswerMessage(
            outcome: GeolocationOutcomeMessage.located,
            reading: _reading(),
          ),
        );

        expect(
          await fix,
          const GeolocationFix.located(
            position: [6.86, 45.83],
            accuracyMeters: 12,
          ),
        );
        expect(native.log, ['readStanding', 'lastReading', 'requestReading']);
      },
    );

    test('asked for, marked invalid by a negative accuracy, is refused as '
        'unavailable', () async {
      final native = _NativeGeolocation();

      final fix = DeviceGeolocation().locate();
      await _settle();
      native.answer(
        GeolocationAnswerMessage(
          outcome: GeolocationOutcomeMessage.located,
          reading: _reading(accuracyMeters: -1),
        ),
      );

      expect(
        await fix,
        const GeolocationFix.refused(GeolocationRefusal.unavailable),
      );
    });

    test('asked for, of no stated accuracy, reads as one of none', () async {
      final native = _NativeGeolocation();

      final fix = DeviceGeolocation().locate();
      await _settle();
      native.answer(
        GeolocationAnswerMessage(
          outcome: GeolocationOutcomeMessage.located,
          reading: _reading(accuracyMeters: null),
        ),
      );

      expect(
        await fix,
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 0,
        ),
      );
    });

    const refusals = {
      GeolocationOutcomeMessage.denied: GeolocationRefusal.denied,
      GeolocationOutcomeMessage.unavailable: GeolocationRefusal.unavailable,
    };
    for (final MapEntry(key: outcome, value: refusal) in refusals.entries) {
      test('the platform settles as ${outcome.name} is refused as '
          '${refusal.id}', () async {
        final native = _NativeGeolocation();

        final fix = DeviceGeolocation().locate();
        await _settle();
        native.answer(GeolocationAnswerMessage(outcome: outcome));

        expect(await fix, GeolocationFix.refused(refusal));
      });
    }

    test(
      'asked for twice while awaited is asked of the platform once',
      () async {
        final native = _NativeGeolocation();
        final geolocation = DeviceGeolocation();

        final first = geolocation.locate();
        final second = geolocation.locate();
        await _settle();
        native.answer(
          GeolocationAnswerMessage(
            outcome: GeolocationOutcomeMessage.located,
            reading: _reading(),
          ),
        );

        expect(await first, await second);
        expect(native.requests, hasLength(1));
        expect(
          native.log.where((method) => method == 'readStanding'),
          hasLength(1),
        );
      },
    );

    test('is refused as no_api where no native side answers', () async {
      expect(
        await DeviceGeolocation().locate(),
        const GeolocationFix.refused(GeolocationRefusal.noApi),
      );
    });

    testWidgets('none arrives within ten seconds is refused as unavailable', (
      tester,
    ) async {
      final native = _NativeGeolocation();
      GeolocationFix? answered;

      unawaited(DeviceGeolocation().locate().then((fix) => answered = fix));
      await tester.pump(const Duration(seconds: 9));
      expect(answered, isNull);
      expect(native.log, ['readStanding', 'lastReading', 'requestReading']);

      await tester.pump(const Duration(seconds: 1));
      expect(
        answered,
        const GeolocationFix.refused(GeolocationRefusal.unavailable),
      );
      expect(native.log.last, 'cancelReading');
    });
  });
}
