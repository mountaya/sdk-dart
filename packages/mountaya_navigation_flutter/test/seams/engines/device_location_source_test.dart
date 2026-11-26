import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';
import 'package:mountaya_navigation_flutter/src/seams/pigeon/messages.g.dart';

const _prefix = 'dev.flutter.pigeon.mountaya_navigation_flutter';
const _methods = [
  'readStanding',
  'recheckPermission',
  'setRate',
  'setBackgroundUpdates',
];

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The native reader as a test plays it: what each command answers, what it was asked, and the
/// fixes it tells while it is listened to.
final class _NativeLocation {
  _NativeLocation() {
    _answer('readStanding', (_) => standing);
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
          _sink = events;
        },
        onCancel: (arguments) {
          cancels += 1;
          _sink = null;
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

  /// Whether `setRate` fails, as a channel's failure.
  bool refusesRate = false;
  int rechecks = 0;
  int listens = 0;
  int cancels = 0;
  final List<LocationRateMessage> rateRequests = [];
  final List<bool> backgroundRequests = [];
  MockStreamHandlerEventSink? _sink;

  /// Tells [event] where the reader is listened to, and answers whether it was.
  bool tell(LocationEventMessage event) {
    final sink = _sink;
    if (sink == null) return false;
    sink.success(event);
    return true;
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
      (message) async => reply(message as List<Object?>?),
    );
  }

  static void clear() {
    for (final method in _methods) {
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

  tearDown(_NativeLocation.clear);

  test(
    'each fix the reader tells is stated as longitude then latitude',
    () async {
      final native = _NativeLocation();
      final source = DeviceLocationSource();
      final stated = <List<double>>[];

      source.start(stated.add);
      await _settle();
      native
        ..tell(
          LocationFixEvent(longitude: 6.86, latitude: 45.83, accuracyMeters: 4),
        )
        ..tell(LocationFixEvent(longitude: 6.87, latitude: 45.84));
      await _settle();

      expect(stated, [
        [6.86, 45.83],
        [6.87, 45.84],
      ]);
      source.close();
    },
  );

  test('nothing is read before a start or after a stop, and a start that '
      'reads reads once', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource();
    final stated = <List<double>>[];
    await _settle();
    expect(native.listens, 0);

    source
      ..start(stated.add)
      ..start(stated.add);
    await _settle();
    expect(native.listens, 1);
    expect(native.backgroundRequests, [false]);

    source
      ..stop()
      ..stop();
    await _settle();
    expect(native.cancels, 1);
    expect(native.tell(LocationFixEvent(longitude: 1, latitude: 1)), isFalse);
    expect(stated, isEmpty);

    source.start(stated.add);
    await _settle();
    expect(native.listens, 2);
    source.close();
    await _settle();
    expect(native.cancels, 2);
  });

  test('a source reads at the navigation rate unless it is made with '
      'another', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource();

    source.start((_) {});
    await _settle();

    expect(source.rate, LocationRate.navigation);
    expect(native.rateRequests, [LocationRateMessage.navigation]);
    source.close();
  });

  test('a source made for walking asks the native reader for the walking rate '
      'on each start, and states each fix it reads', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource(rate: LocationRate.walking);
    final stated = <List<double>>[];

    source.start(stated.add);
    await _settle();
    native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
    await _settle();
    source.stop();
    await _settle();
    source.start(stated.add);
    await _settle();

    expect(source.rate, LocationRate.walking);
    expect(native.rateRequests, [
      LocationRateMessage.walking,
      LocationRateMessage.walking,
    ]);
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('background updates are asked for where the app asks, and a refusal '
      'is told to onError while the fixes go on', () async {
    final native = _NativeLocation();
    final errors = <Object>[];
    final source = DeviceLocationSource(
      backgroundUpdates: true,
      onError: errors.add,
    );
    final stated = <List<double>>[];

    source.start(stated.add);
    await _settle();
    native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
    await _settle();

    expect(source.backgroundUpdates, isTrue);
    expect(native.backgroundRequests, [true]);
    expect(errors, [
      isA<LocationException>()
          .having(
            (error) => error.kind,
            'kind',
            LocationExceptionKind.backgroundUndeclared,
          )
          .having(
            (error) => error.message,
            'message',
            contains('ACCESS_BACKGROUND_LOCATION'),
          ),
    ]);
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('a refusal with no onError is dropped, with no error in the zone the '
      'source was started in', () async {
    final native = _NativeLocation()..declaresAudio = false;
    final uncaught = <Object>[];
    final stated = <List<double>>[];
    final source = DeviceLocationSource(backgroundUpdates: true);

    await runZonedGuarded(() async {
      source.start(stated.add);
      await _settle();
      native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();
    }, (error, stackTrace) => uncaught.add(error));

    expect(uncaught, isEmpty);
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('background updates the app declares are read with no error', () async {
    final native = _NativeLocation()..declaresBackground = true;
    final errors = <Object>[];
    final source = DeviceLocationSource(
      backgroundUpdates: true,
      onError: errors.add,
    );

    source.start((_) {});
    await _settle();

    expect(native.backgroundRequests, [true]);
    expect(errors, isEmpty);
    source.close();
  });

  test('background updates on an app that declares no background audio are '
      'told to onError as the source starts, and read with the screen '
      'off', () async {
    final native = _NativeLocation()
      ..declaresBackground = true
      ..declaresAudio = false;
    final errors = <Object>[];
    final source = DeviceLocationSource(
      backgroundUpdates: true,
      onError: errors.add,
    );
    final stated = <List<double>>[];

    source.start(stated.add);
    await _settle();
    native.tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
    await _settle();

    expect(native.backgroundRequests, [true]);
    expect(errors, [
      isA<LocationException>()
          .having(
            (error) => error.kind,
            'kind',
            LocationExceptionKind.audioUndeclared,
          )
          .having((error) => error.message, 'message', contains('`audio`')),
    ]);
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('each failure of the native reader is told to onError as a '
      'LocationException of its kind, and the fixes go on', () async {
    final native = _NativeLocation();
    final errors = <Object>[];
    final source = DeviceLocationSource(onError: errors.add);
    final stated = <List<double>>[];

    source.start(stated.add);
    await _settle();
    native
      ..tell(LocationFailureEvent(failure: LocationFailureMessage.noProvider))
      ..tell(
        LocationFailureEvent(
          failure: LocationFailureMessage.permissionRevoked,
          detail: 'uid 10123 lacks ACCESS_FINE_LOCATION',
        ),
      )
      ..tell(
        LocationFailureEvent(failure: LocationFailureMessage.providerDisabled),
      )
      ..tell(
        LocationFailureEvent(
          failure: LocationFailureMessage.platformFailed,
          detail: 'kCLErrorDomain 0: The operation couldn’t be completed.',
        ),
      )
      ..tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
    await _settle();

    expect(errors, [
      const LocationException(LocationExceptionKind.noProvider),
      const LocationException(
        LocationExceptionKind.permissionRevoked,
        detail: 'uid 10123 lacks ACCESS_FINE_LOCATION',
      ),
      const LocationException(LocationExceptionKind.providerDisabled),
      const LocationException(
        LocationExceptionKind.platformFailed,
        detail: 'kCLErrorDomain 0: The operation couldn’t be completed.',
      ),
    ]);
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('a failure of the reader with no onError is dropped, the fixes go on, '
      'and a change of access still shows in the standings', () async {
    final native = _NativeLocation();
    final uncaught = <Object>[];
    final stated = <List<double>>[];
    final source = DeviceLocationSource();
    final told = <LocationStanding?>[];
    final listening = source.subscribe().listen(told.add);
    addTearDown(listening.cancel);

    await runZonedGuarded(() async {
      source.start(stated.add);
      await _settle();
      native
        ..tell(
          LocationFailureEvent(
            failure: LocationFailureMessage.providerDisabled,
          ),
        )
        ..tell(
          LocationFailureEvent(
            failure: LocationFailureMessage.permissionRevoked,
            detail: 'kCLErrorDomain 1: denied',
          ),
        )
        ..tell(
          LocationStandingEvent(
            standing: LocationStandingMessage(
              authorization: LocationAuthorizationMessage.denied,
              accuracy: LocationAccuracyMessage.full,
            ),
          ),
        )
        ..tell(LocationFixEvent(longitude: 6.86, latitude: 45.83));
      await _settle();
    }, (error, stackTrace) => uncaught.add(error));

    expect(uncaught, isEmpty);
    expect(stated, [
      [6.86, 45.83],
    ]);
    expect(
      told.last,
      const LocationStanding(
        authorization: LocationAuthorization.denied,
        accuracy: LocationAccuracy.full,
      ),
    );
    source.close();
  });

  test('with no onError, a failure of the reader and a refused request are '
      'each dropped, and a channel\'s failure too', () async {
    final native = _NativeLocation()..refusesRate = true;
    final uncaught = <Object>[];
    final source = DeviceLocationSource(backgroundUpdates: true);

    await runZonedGuarded(() async {
      source.start((_) {});
      await _settle();
      native.tell(
        LocationFailureEvent(failure: LocationFailureMessage.providerDisabled),
      );
      await _settle();
    }, (error, stackTrace) => uncaught.add(error));

    expect(uncaught, isEmpty);
    source.close();
  });

  test('a position the platform cannot fix yet is told to no one, and the '
      'fixes go on', () async {
    final native = _NativeLocation();
    final errors = <Object>[];
    final source = DeviceLocationSource(onError: errors.add);
    final stated = <List<double>>[];

    source.start(stated.add);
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
    expect(stated, [
      [6.86, 45.83],
    ]);
    source.close();
  });

  test('a failure told after a stop reaches no one', () async {
    final native = _NativeLocation();
    final errors = <Object>[];
    final source = DeviceLocationSource(onError: errors.add);

    source.start((_) {});
    await _settle();
    source.stop();
    await _settle();

    expect(
      native.tell(
        LocationFailureEvent(failure: LocationFailureMessage.providerDisabled),
      ),
      isFalse,
      reason: 'the reader is not listened to',
    );
    expect(errors, isEmpty);
    source.close();
  });

  test('a fix the engine refuses is dropped, and the next is stated', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource();
    final stated = <List<double>>[];
    var refuse = true;

    source.start((position) {
      if (refuse) {
        refuse = false;
        throw ArgumentError.value(position, 'position', 'refused');
      }
      stated.add(position);
    });
    await _settle();
    native
      ..tell(LocationFixEvent(longitude: 1, latitude: 1))
      ..tell(LocationFixEvent(longitude: 2, latitude: 2));
    await _settle();

    expect(stated, [
      [2.0, 2.0],
    ]);
    source.close();
  });

  test('the standing is read on a recheck and told as the reader tells '
      'it', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource();
    final told = <LocationStanding?>[];
    final listening = source.subscribe().listen(told.add);
    addTearDown(listening.cancel);
    expect(source.standing, isNull);

    final read = await source.recheckPermission();
    expect(native.rechecks, 1);
    expect(
      read,
      const LocationStanding(
        authorization: LocationAuthorization.whenInUse,
        accuracy: LocationAccuracy.full,
      ),
    );
    expect(source.standing, read);

    source.start((_) {});
    await _settle();
    native.tell(
      LocationStandingEvent(
        standing: LocationStandingMessage(
          authorization: LocationAuthorizationMessage.denied,
          accuracy: LocationAccuracyMessage.reduced,
        ),
      ),
    );
    await _settle();

    const denied = LocationStanding(
      authorization: LocationAuthorization.denied,
      accuracy: LocationAccuracy.reduced,
    );
    expect(source.standing, denied);
    expect(told, [read, denied]);
    source.close();
  });

  test('a close stops the reader and ends the standings, and a start after '
      'it reads nothing', () async {
    final native = _NativeLocation();
    final source = DeviceLocationSource();
    var done = false;
    final listening = source.subscribe().listen(
      (_) {},
      onDone: () => done = true,
    );
    addTearDown(listening.cancel);
    source.start((_) {});
    await _settle();

    source
      ..close()
      ..close()
      ..start((_) {});
    await _settle();

    expect(done, isTrue);
    expect(native.listens, 1);
    expect(native.cancels, 1);
    await expectLater(source.recheckPermission(), throwsStateError);
  });
}
