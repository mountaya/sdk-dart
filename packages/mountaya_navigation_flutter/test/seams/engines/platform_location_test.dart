import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_accuracy.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_authorization.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_exception.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_exception_kind.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_fix.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_rate.dart';
import 'package:mountaya_navigation_flutter/src/seams/contracts/location_standing.dart';
import 'package:mountaya_navigation_flutter/src/seams/engines/platform_location.dart';
import 'package:mountaya_navigation_flutter/src/seams/pigeon/messages.g.dart';

const _prefix = 'dev.flutter.pigeon.mountaya_navigation_flutter';

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The native side as a test plays it: what each command answers, and what it was asked.
final class _NativeLocation {
  _NativeLocation() {
    _answer('readStanding', (_) {
      reads += 1;
      return standing;
    });
    _answer('recheckPermission', (_) {
      rechecks += 1;
      return standing;
    });
    _reply('setRate', (arguments) {
      final rate = arguments?.first;
      if (rate is! LocationRateMessage) throw StateError('no rate: $arguments');
      rateRequests.add(rate);
      // A refusal is the error a host API answers: its code, its message and its details.
      return refusesRate
          ? <Object?>['rate-refused', 'the reader refused the rate', null]
          : <Object?>[null];
    });
    _answer('setBackgroundUpdates', (arguments) {
      final enabled = arguments?.first;
      if (enabled is! bool) throw StateError('no flag: $arguments');
      backgroundRequests.add(enabled);
      if (!enabled) return BackgroundUpdatesMessage.off;
      if (!declaresBackground) {
        return declaresAudio
            ? BackgroundUpdatesMessage.refused
            : BackgroundUpdatesMessage.refusedWithoutAudio;
      }
      return declaresAudio
          ? BackgroundUpdatesMessage.on
          : BackgroundUpdatesMessage.onWithoutAudio;
    });
    _messenger.setMockStreamHandler(
      _events,
      MockStreamHandler.inline(
        onListen: (arguments, events) {
          listens += 1;
          sink = events;
          log.add('listen');
        },
        onCancel: (arguments) {
          cancels += 1;
          sink = null;
          log.add('cancel');
        },
      ),
    );
  }

  static final EventChannel _events = const EventChannel(
    '$_prefix.NavigationEventApi.locationEvents',
    pigeonMethodCodec,
  );

  LocationStandingMessage standing = LocationStandingMessage(
    authorization: LocationAuthorizationMessage.whenInUse,
    accuracy: LocationAccuracyMessage.full,
  );
  bool declaresBackground = false;
  bool declaresAudio = true;
  bool refusesRate = false;
  int reads = 0;
  int rechecks = 0;
  int listens = 0;
  int cancels = 0;
  final List<LocationRateMessage> rateRequests = [];
  final List<bool> backgroundRequests = [];
  final List<String> log = [];
  MockStreamHandlerEventSink? sink;

  void tell(LocationEventMessage event) {
    final sink = this.sink;
    if (sink == null) throw StateError('the reader is not listened to');
    sink.success(event);
  }

  void _answer(
    String method,
    Object? Function(List<Object?>? arguments) answer,
  ) => _reply(method, (arguments) => <Object?>[answer(arguments)]);

  /// Answers [method] with the whole reply [reply] makes: the value alone where it succeeds, and
  /// the code, the message and the details where it fails.
  void _reply(
    String method,
    List<Object?> Function(List<Object?>? arguments) reply,
  ) {
    _messenger.setMockDecodedMessageHandler<Object?>(
      BasicMessageChannel<Object?>(
        '$_prefix.LocationHostApi.$method',
        LocationHostApi.pigeonChannelCodec,
      ),
      (message) async {
        log.add(method);
        return reply(message as List<Object?>?);
      },
    );
  }

  static void clear() {
    for (final method in [
      'readStanding',
      'recheckPermission',
      'setRate',
      'setBackgroundUpdates',
    ]) {
      _messenger.setMockMessageHandler(
        '$_prefix.LocationHostApi.$method',
        null,
      );
    }
    _messenger.setMockStreamHandler(_events, null);
  }
}

/// Lets every message and event in flight arrive.
Future<void> _settle() async {
  for (var turn = 0; turn < 10; turn += 1) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _NativeLocation native;
  late PlatformLocation location;

  setUp(() {
    native = _NativeLocation();
    location = PlatformLocation();
  });

  tearDown(() {
    location.close();
    _NativeLocation.clear();
  });

  group('the standing', () {
    test('is null before any read', () {
      expect(location.state, isNull);
    });

    const authorizations = {
      LocationAuthorizationMessage.notDetermined:
          LocationAuthorization.notDetermined,
      LocationAuthorizationMessage.restricted: LocationAuthorization.restricted,
      LocationAuthorizationMessage.denied: LocationAuthorization.denied,
      LocationAuthorizationMessage.whenInUse: LocationAuthorization.whenInUse,
      LocationAuthorizationMessage.always: LocationAuthorization.always,
    };
    const accuracies = {
      LocationAccuracyMessage.full: LocationAccuracy.full,
      LocationAccuracyMessage.reduced: LocationAccuracy.reduced,
    };
    for (final MapEntry(key: authorization, value: expectedAuthorization)
        in authorizations.entries) {
      for (final MapEntry(key: accuracy, value: expectedAccuracy)
          in accuracies.entries) {
        test(
          'reads ${authorization.name} at ${accuracy.name} as it is',
          () async {
            native.standing = LocationStandingMessage(
              authorization: authorization,
              accuracy: accuracy,
            );
            final expected = LocationStanding(
              authorization: expectedAuthorization,
              accuracy: expectedAccuracy,
            );

            expect(await location.readStanding(), expected);
            expect(location.state, expected);
          },
        );
      }
    }

    test('is read again on recheckPermission, and each change told', () async {
      final told = <LocationStanding?>[];
      final listening = location.subscribe().listen(told.add);
      addTearDown(listening.cancel);

      await location.readStanding();
      await location.recheckPermission();
      native.standing = LocationStandingMessage(
        authorization: LocationAuthorizationMessage.whenInUse,
        accuracy: LocationAccuracyMessage.reduced,
      );
      final rechecked = await location.recheckPermission();
      await _settle();

      expect(native.rechecks, 2);
      expect(
        rechecked,
        const LocationStanding(
          authorization: LocationAuthorization.whenInUse,
          accuracy: LocationAccuracy.reduced,
        ),
      );
      expect(told, [
        const LocationStanding(
          authorization: LocationAuthorization.whenInUse,
          accuracy: LocationAccuracy.full,
        ),
        rechecked,
      ]);
    });

    test('is held as the reader tells it while fixes are read', () async {
      final subscription = location.fixes().listen((_) {});
      addTearDown(subscription.cancel);
      await _settle();

      native.tell(
        LocationStandingEvent(
          standing: LocationStandingMessage(
            authorization: LocationAuthorizationMessage.always,
            accuracy: LocationAccuracyMessage.full,
          ),
        ),
      );
      await _settle();

      expect(
        location.state,
        const LocationStanding(
          authorization: LocationAuthorization.always,
          accuracy: LocationAccuracy.full,
        ),
      );
    });

    test('is told once where the reader tells it again unchanged, as each '
        'native side tells every standing it reads', () async {
      final told = <LocationStanding?>[];
      final listening = location.subscribe().listen(told.add);
      addTearDown(listening.cancel);
      final subscription = location.fixes().listen((_) {});
      addTearDown(subscription.cancel);
      await _settle();

      LocationStandingEvent always() => LocationStandingEvent(
        standing: LocationStandingMessage(
          authorization: LocationAuthorizationMessage.always,
          accuracy: LocationAccuracyMessage.full,
        ),
      );
      native
        ..tell(always())
        ..tell(always());
      await _settle();

      expect(told, [
        const LocationStanding(
          authorization: LocationAuthorization.always,
          accuracy: LocationAccuracy.full,
        ),
      ]);
    });
  });

  group('the fixes', () {
    test('listening starts the reader and cancelling stops it', () async {
      final subscription = location.fixes().listen((_) {});
      await _settle();

      expect(native.listens, 1);
      expect(native.cancels, 0);
      expect(native.log, ['setRate', 'setBackgroundUpdates', 'listen']);

      await subscription.cancel();
      await _settle();

      expect(native.cancels, 1);
    });

    test('nothing starts before the stream is listened to', () async {
      location.fixes();
      await _settle();

      expect(native.listens, 0);
      expect(native.rateRequests, isEmpty);
      expect(native.backgroundRequests, isEmpty);
    });

    test('two readers share the one native reader', () async {
      final first = location.fixes().listen((_) {});
      final second = location.fixes().listen((_) {});
      await _settle();
      expect(native.listens, 1);

      await first.cancel();
      await _settle();
      expect(native.cancels, 0);

      await second.cancel();
      await _settle();
      expect(native.cancels, 1);
    });

    test('a fix the reader tells arrives with its accuracy', () async {
      final fixes = <LocationFix>[];
      final subscription = location.fixes().listen(fixes.add);
      addTearDown(subscription.cancel);
      await _settle();

      native
        ..tell(
          LocationFixEvent(longitude: 6.86, latitude: 45.83, accuracyMeters: 4),
        )
        ..tell(LocationFixEvent(longitude: 6.87, latitude: 45.84));
      await _settle();

      expect(fixes, [
        const LocationFix(position: [6.86, 45.83], accuracyMeters: 4),
        const LocationFix(position: [6.87, 45.84]),
      ]);
    });

    test(
      'a fix the platform marks invalid, by a negative accuracy, is dropped, '
      'and the fixes go on',
      () async {
        final fixes = <LocationFix>[];
        final errors = <Object>[];
        final subscription = location.fixes().listen(
          fixes.add,
          onError: errors.add,
        );
        addTearDown(subscription.cancel);
        await _settle();

        native
          ..tell(
            LocationFixEvent(longitude: 0, latitude: 0, accuracyMeters: -1),
          )
          ..tell(
            LocationFixEvent(
              longitude: 6.86,
              latitude: 45.83,
              accuracyMeters: 0,
            ),
          );
        await _settle();

        expect(errors, isEmpty);
        expect(fixes, [
          const LocationFix(position: [6.86, 45.83], accuracyMeters: 0),
        ]);
      },
    );

    test('ask for the navigation rate unless another is asked for', () async {
      final subscription = location.fixes().listen((_) {});
      addTearDown(subscription.cancel);
      await _settle();

      expect(native.rateRequests, [LocationRateMessage.navigation]);
    });

    test('ask for the walking rate where the host asks, before the reader '
        'starts', () async {
      final subscription = location
          .fixes(rate: LocationRate.walking)
          .listen((_) {});
      addTearDown(subscription.cancel);
      await _settle();

      expect(native.rateRequests, [LocationRateMessage.walking]);
      expect(native.log, ['setRate', 'setBackgroundUpdates', 'listen']);
    });

    test('the latest reader listened to names the rate the one native reader '
        'reads at', () async {
      final first = location.fixes().listen((_) {});
      addTearDown(first.cancel);
      await _settle();
      final second = location.fixes(rate: LocationRate.walking).listen((_) {});
      addTearDown(second.cancel);
      await _settle();

      expect(native.listens, 1);
      expect(native.rateRequests, [
        LocationRateMessage.navigation,
        LocationRateMessage.walking,
      ]);
    });

    test('report a rate the channel fails to set, and go on with the '
        'fixes', () async {
      native.refusesRate = true;
      final fixes = <LocationFix>[];
      final errors = <Object>[];
      final subscription = location
          .fixes(rate: LocationRate.walking)
          .listen(fixes.add, onError: errors.add);
      addTearDown(subscription.cancel);
      await _settle();

      native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();

      expect(errors, [
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'rate-refused',
        ),
      ]);
      expect(fixes, [
        const LocationFix(position: [6.86, 45.83]),
      ]);
    });

    test('ask for no background updates unless asked to', () async {
      final subscription = location.fixes().listen((_) {});
      addTearDown(subscription.cancel);
      await _settle();

      expect(native.backgroundRequests, [false]);
    });

    test('ask for background updates where the host asks', () async {
      native.declaresBackground = true;
      final errors = <Object>[];
      final subscription = location
          .fixes(backgroundUpdates: true)
          .listen((_) {}, onError: errors.add);
      addTearDown(subscription.cancel);
      await _settle();

      expect(native.backgroundRequests, [true]);
      expect(errors, isEmpty);
    });

    test(
      'report a refused background request and go on with the fixes',
      () async {
        final fixes = <LocationFix>[];
        final errors = <Object>[];
        final subscription = location
            .fixes(backgroundUpdates: true)
            .listen(fixes.add, onError: errors.add);
        addTearDown(subscription.cancel);
        await _settle();

        native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
        await _settle();

        expect(errors, [
          const LocationException(LocationExceptionKind.backgroundUndeclared),
        ]);
        expect(fixes, [
          const LocationFix(position: [6.86, 45.83]),
        ]);
      },
    );

    test('report both background modes missing, the location mode first, '
        'where the app declares neither, and go on with the fixes', () async {
      native.declaresAudio = false;
      final fixes = <LocationFix>[];
      final errors = <Object>[];
      final subscription = location
          .fixes(backgroundUpdates: true)
          .listen(fixes.add, onError: errors.add);
      addTearDown(subscription.cancel);
      await _settle();

      native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();

      expect(errors, const [
        LocationException(LocationExceptionKind.backgroundUndeclared),
        LocationException(LocationExceptionKind.audioUndeclared),
      ]);
      expect(fixes, [
        const LocationFix(position: [6.86, 45.83]),
      ]);
    });

    test('report background updates on an app that declares no background '
        'audio, and go on with the fixes', () async {
      native
        ..declaresBackground = true
        ..declaresAudio = false;
      final fixes = <LocationFix>[];
      final errors = <Object>[];
      final subscription = location
          .fixes(backgroundUpdates: true)
          .listen(fixes.add, onError: errors.add);
      addTearDown(subscription.cancel);
      await _settle();

      native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();

      expect(errors, [
        isA<LocationException>()
            .having(
              (error) => error.kind,
              'kind',
              LocationExceptionKind.audioUndeclared,
            )
            .having(
              (error) => error.message,
              'message',
              allOf(contains('`audio`'), contains('UIBackgroundModes')),
            ),
      ]);
      expect(fixes, [
        const LocationFix(position: [6.86, 45.83]),
      ]);
    });

    test('report no missing audio where no background updates are asked '
        'for', () async {
      native
        ..declaresBackground = true
        ..declaresAudio = false;
      final errors = <Object>[];
      final subscription = location.fixes().listen((_) {}, onError: errors.add);
      addTearDown(subscription.cancel);
      await _settle();

      expect(native.backgroundRequests, [false]);
      expect(errors, isEmpty);
    });

    const failures = {
      LocationFailureMessage.noProvider: LocationExceptionKind.noProvider,
      LocationFailureMessage.permissionRevoked:
          LocationExceptionKind.permissionRevoked,
      LocationFailureMessage.providerDisabled:
          LocationExceptionKind.providerDisabled,
      LocationFailureMessage.platformFailed:
          LocationExceptionKind.platformFailed,
    };
    for (final MapEntry(key: message, value: kind) in failures.entries) {
      test('report a ${message.name} failure of the reader as its kind, and go '
          'on with the fixes', () async {
        final fixes = <LocationFix>[];
        final errors = <Object>[];
        final subscription = location.fixes().listen(
          fixes.add,
          onError: errors.add,
        );
        addTearDown(subscription.cancel);
        await _settle();

        native
          ..tell(LocationFailureEvent(failure: message, detail: 'the words'))
          ..tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
        await _settle();

        expect(errors, [LocationException(kind, detail: 'the words')]);
        expect(fixes, [
          const LocationFix(position: [6.86, 45.83]),
        ]);
      });
    }

    test('report no position the platform cannot fix yet, and go on with the '
        'fixes', () async {
      final fixes = <LocationFix>[];
      final errors = <Object>[];
      final subscription = location.fixes().listen(
        fixes.add,
        onError: errors.add,
      );
      addTearDown(subscription.cancel);
      await _settle();

      native
        ..tell(
          LocationFailureEvent(
            failure: LocationFailureMessage.locationUnknown,
            detail: 'kCLErrorDomain 0: The operation couldn’t be completed.',
          ),
        )
        ..tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();

      expect(errors, isEmpty);
      expect(fixes, [
        const LocationFix(position: [6.86, 45.83]),
      ]);
    });

    test('report a failure to every reader of the one native reader', () async {
      final first = <Object>[];
      final second = <Object>[];
      final one = location.fixes().listen((_) {}, onError: first.add);
      addTearDown(one.cancel);
      final other = location.fixes().listen((_) {}, onError: second.add);
      addTearDown(other.cancel);
      await _settle();

      native.tell(
        LocationFailureEvent(failure: LocationFailureMessage.providerDisabled),
      );
      await _settle();

      const failure = LocationException(LocationExceptionKind.providerDisabled);
      expect(first, [failure]);
      expect(second, [failure]);
    });
  });

  group('close', () {
    test('ends the fixes and the states, and stops the reader', () async {
      var fixesDone = false;
      var statesDone = false;
      final listeningToFixes = location.fixes().listen(
        (_) {},
        onDone: () => fixesDone = true,
      );
      addTearDown(listeningToFixes.cancel);
      final listeningToStates = location.subscribe().listen(
        (_) {},
        onDone: () => statesDone = true,
      );
      addTearDown(listeningToStates.cancel);
      await _settle();

      location.close();
      await _settle();

      expect(fixesDone, isTrue);
      expect(statesDone, isTrue);
      expect(native.cancels, 1);
      expect(location.isClosed, isTrue);
    });

    test('keeps the state and refuses every command after', () async {
      final standing = await location.readStanding();

      location
        ..close()
        ..close();

      expect(location.state, standing);
      await expectLater(location.readStanding(), throwsStateError);
      await expectLater(location.recheckPermission(), throwsStateError);
      expect(location.fixes, throwsStateError);
    });
  });
}
