import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_consumer_app/sdk.dart';

/// Pumps until [done] holds, a tenth of a second at a time, for at most [turns] of them.
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  int turns = 300,
}) async {
  for (var turn = 0; turn < turns && !done(); turn += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A route that departs east for about 217 m, turns north for about 222 m, and arrives: a walk a
/// replay at 100 m/s ends in under five seconds.
const NavigationRoute _turning = NavigationRoute(
  line: [
    [6.8652, 45.9237],
    [6.8680, 45.9237],
    [6.8680, 45.9257],
  ],
  steps: [
    NavigationStep(
      fromIndex: 0,
      toIndex: 1,
      maneuver: rest_schema.ManeuverType.depart,
      name: 'Chemin',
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
);

/// A voice that keeps every instruction it is handed: an app's own voice.
final class _RecordingVoice implements NavigationVoice {
  final List<NavigationInstruction> said = [];

  List<NavigationInstructionKey> get keys => [
    for (final instruction in said) instruction.key,
  ];

  @override
  void say(NavigationInstruction instruction) => said.add(instruction);

  @override
  void hush() {}
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The replay is paced on the device's own monotonic clock here, no zone setting one, and its
  // start is stated as the route lands, so a route followed again after an arrival is walked from
  // its start rather than read at the end of the last walk.
  testWidgets('a replay walked to its arrival walks the same route from its '
      'start once started again, its departure said', (tester) async {
    final voice = _RecordingVoice();
    final navigation = DeviceNavigationEngine<String>(
      route: (request, signal) async => _turning,
      location: ReplayLocationSource(
        metersPerSecond: 100,
        interval: const Duration(milliseconds: 50),
      ),
      voice: voice,
    );
    addTearDown(navigation.close);

    navigation.start('summit');
    await _pumpUntil(
      tester,
      () => navigation.state.status == NavigationStatus.arrived,
    );
    expect(navigation.state.status, NavigationStatus.arrived);
    expect(voice.keys, [
      NavigationInstructionKey.depart,
      NavigationInstructionKey.turnLeft,
      NavigationInstructionKey.goalPlain,
    ]);

    navigation
      ..stop()
      ..start('summit');
    await _pumpUntil(tester, () => voice.said.length > 3, turns: 50);
    expect(voice.keys.skip(3).first, NavigationInstructionKey.depart);
    expect(navigation.state.status, isNot(NavigationStatus.arrived));

    await _pumpUntil(
      tester,
      () => navigation.state.status == NavigationStatus.arrived,
    );
    expect(navigation.state.status, NavigationStatus.arrived);
    expect(voice.keys.skip(3), [
      NavigationInstructionKey.depart,
      NavigationInstructionKey.turnLeft,
      NavigationInstructionKey.goalPlain,
    ]);
  });

  // The app declares no background location mode and no background audio mode, and holds no
  // location access: the native reader refuses the background updates, which reach onError over
  // the channel as a LocationException of its kind, the missing audio mode beside it on iOS, and
  // reads nothing. Every failure it reports is a LocationException.
  testWidgets('background updates on an app that declares no background mode '
      'are refused through onError, and nothing is read without location '
      'access', (tester) async {
    final errors = <Object>[];
    final stated = <List<double>>[];
    final location = DeviceLocationSource(
      backgroundUpdates: true,
      onError: errors.add,
    );
    addTearDown(location.close);

    location.start(stated.add);
    await _pumpUntil(tester, () => errors.isNotEmpty, turns: 50);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      errors,
      contains(
        const LocationException(LocationExceptionKind.backgroundUndeclared),
      ),
    );
    expect(
      errors.contains(
        const LocationException(LocationExceptionKind.audioUndeclared),
      ),
      defaultTargetPlatform == TargetPlatform.iOS,
      reason: 'iOS alone has a background audio mode to declare',
    );
    expect(errors, everyElement(isA<LocationException>()));
    expect(stated, isEmpty, reason: 'the app holds no location access');
    location.stop();
  });

  // In the foreground the audio session is the app's to take, so a sentence said tells no
  // refusal of its audio; the answer that carries one crosses the channel either way.
  testWidgets('a sentence said in the foreground tells no refusal of its '
      'audio', (tester) async {
    final told = <Object>[];
    final voice = SpeechNavigationVoice(
      words: (instruction) => 'Turn left onto ${instruction.name}',
      language: 'en-US',
      onError: told.add,
    );

    await voice.prepare();
    voice.say(
      stepInstruction(
        const NavigationStep(
          fromIndex: 0,
          toIndex: 1,
          maneuver: rest_schema.ManeuverType.turnLeft,
          name: 'Sentier',
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(told, isEmpty);
    await voice.close();
  });
}
