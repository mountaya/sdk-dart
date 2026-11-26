import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';
import 'package:mountaya_navigation_flutter/src/seams/engines/report_dropped_failure.dart';
import 'package:mountaya_navigation_flutter/src/seams/pigeon/messages.g.dart';

const _prefix = 'dev.flutter.pigeon.mountaya_navigation_flutter';

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

final EventChannel _locationEvents = const EventChannel(
  '$_prefix.NavigationEventApi.locationEvents',
  pigeonMethodCodec,
);

/// Answers [method] of the host API [api] with what [answer] gives.
void _answer(
  String api,
  String method,
  MessageCodec<Object?> codec,
  Object? Function() answer,
) => _messenger.setMockDecodedMessageHandler<Object?>(
  BasicMessageChannel<Object?>('$_prefix.$api.$method', codec),
  (message) async => <Object?>[answer()],
);

/// What [work] writes through `debugPrint`, the console a debug build writes to, each line once.
Future<List<String?>> _written(Future<void> Function() work) async {
  final written = <String?>[];
  final writing = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) => written.add(message);
  try {
    await work();
  } finally {
    debugPrint = writing;
  }
  return written;
}

/// Lets every message and event in flight arrive.
Future<void> _settle() async {
  for (var turn = 0; turn < 10; turn += 1) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    for (final method in ['setRate', 'setBackgroundUpdates']) {
      _messenger.setMockMessageHandler(
        '$_prefix.LocationHostApi.$method',
        null,
      );
    }
    for (final method in ['prepare', 'say', 'hush', 'close']) {
      _messenger.setMockMessageHandler('$_prefix.SpeechHostApi.$method', null);
    }
    _messenger.setMockStreamHandler(_locationEvents, null);
  });

  test('writes a failure dropped once, naming what dropped it, in a debug '
      'build', () async {
    expect(kDebugMode, isTrue);
    final written = await _written(
      () async => reportDroppedFailure(
        'DeviceLocationSource',
        const LocationException(LocationExceptionKind.noProvider),
      ),
    );
    expect(written, [
      allOf(
        startsWith(
          'DeviceLocationSource dropped a failure, since the app gave it no '
          'onError: ',
        ),
        contains('LocationException(noProvider)'),
      ),
    ]);
  });

  test('a location source with no onError writes each failure it drops once, '
      'with nothing in the zone', () async {
    _answer(
      'LocationHostApi',
      'setRate',
      LocationHostApi.pigeonChannelCodec,
      () => null,
    );
    _answer(
      'LocationHostApi',
      'setBackgroundUpdates',
      LocationHostApi.pigeonChannelCodec,
      () => BackgroundUpdatesMessage.refusedWithoutAudio,
    );
    _messenger.setMockStreamHandler(
      _locationEvents,
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
    final uncaught = <Object>[];
    final source = DeviceLocationSource(backgroundUpdates: true);

    final written = await _written(() async {
      await runZonedGuarded(() async {
        source.start((_) {});
        await _settle();
      }, (error, stackTrace) => uncaught.add(error));
    });

    expect(uncaught, isEmpty);
    expect(written, [
      allOf(
        startsWith('DeviceLocationSource dropped a failure'),
        contains('backgroundUndeclared'),
      ),
      allOf(
        startsWith('DeviceLocationSource dropped a failure'),
        contains('audioUndeclared'),
      ),
    ]);
    source.close();
  });

  test('a voice with no onError writes its engine\'s failure to start once, '
      'however many sentences fail after it', () async {
    _answer(
      'SpeechHostApi',
      'prepare',
      SpeechHostApi.pigeonChannelCodec,
      () => SpeechStartMessage(isStarted: false, detail: 'status -1'),
    );
    _answer(
      'SpeechHostApi',
      'say',
      SpeechHostApi.pigeonChannelCodec,
      () => SpeechAnswerMessage(
        outcome: SpeechOutcomeMessage.failed,
        failure: SpeechFailureMessage.engineUnavailable,
        detail: 'status -1',
      ),
    );
    _answer(
      'SpeechHostApi',
      'close',
      SpeechHostApi.pigeonChannelCodec,
      () => null,
    );
    final voice = SpeechNavigationVoice(
      words: (instruction) => 'Turn left',
      language: 'en-GB',
    );

    final written = await _written(() async {
      await voice.prepare();
      voice
        ..say(_turn)
        ..say(_turn);
      await _settle();
    });

    expect(written, [
      allOf(
        startsWith('SpeechNavigationVoice dropped a failure'),
        contains('engineUnavailable'),
        contains('status -1'),
      ),
    ]);
    await voice.close();
  });
}

/// A maneuver the voice says.
final NavigationInstruction _turn = stepInstruction(
  const NavigationStep(
    fromIndex: 0,
    toIndex: 1,
    maneuver: rest_schema.ManeuverType.turnLeft,
    name: 'Sentier',
  ),
);
