# mountaya_navigation_flutter

Follow a Mountaya route on Android and iOS. `DeviceNavigationEngine` is the engine a Flutter app
navigates with: `mountaya_geo`'s machine, written in Dart, with the device's location beside it and
a voice that says each maneuver aloud in your words. Its native sides read the platform and decide
nothing, and it calls nothing either: the route comes from your own client.

It is for a Flutter app that follows routes, with a map or without one: it depends on no MapLibre,
so a navigation app that draws no map ships none. It is one of the five packages of Mountaya's Dart
SDK, published together at one version.

## Install

```sh
flutter pub add mountaya_client mountaya_geo mountaya_navigation_flutter
```

## An example

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
final location = DeviceLocationSource();
final voice = SpeechNavigationVoice(
  language: 'fr-FR',
  words: (instruction) => switch (instruction.key) {
    NavigationInstructionKey.goal ||
    NavigationInstructionKey.goalPlain => 'Vous êtes arrivé',
    _ => '',
  },
);
final navigation = DeviceNavigationEngine<data_schema.DirectionsInput>(
  route: (input, signal) async {
    final found = await mountaya.data.directions(
      input: input,
      options: RequestOptions(signal: signal),
    );
    if (found.routes?.firstOrNull case data_schema.DirectionsRoute(
      geometry: GeoJsonLineString(:final coordinates),
      :final steps,
    )) {
      final read = readDirectionsSteps(
        steps,
        coordinateCount: coordinates.length,
      );
      return NavigationRoute(line: coordinates, steps: read.steps);
    }
    throw Exception('No route joins these waypoints.');
  },
  location: location,
  voice: voice,
);
navigation.start(
  const data_schema.DirectionsInput(
    activity: data_schema.ActivitySlug.hikingAndTrail,
    waypoints: [
      [6.8652, 45.9237],
      [6.9271, 45.9682],
    ],
  ),
);
// The app that made each closes it, the engine first.
navigation.close();
location.close();
await voice.close();
```

It reports exactly what `ScriptedNavigationEngine` reports in your tests: the same status, progress
and arrival, every number Geo's. `navigation.asValueListenable()` reads its state for a
`ValueListenableBuilder`. `ReplayLocationSource` walks each route followed at a speed you name, for
a demo or a test, and `InertLocationSource` and `InertNavigationVoice`, the defaults, state no
position and say nothing.

## Platforms

- Android and iOS. On iOS the plugin is a Swift package, which Flutter builds by default, and a
  CocoaPods pod for an app that turned Swift Package Manager off. Its floors are the ones its own
  platform calls need, so a navigation app is not held to MapLibre's.
- The plugin never asks for location access and declares no location permission: the app asks in
  its own flow, with `NSLocationWhenInUseUsageDescription` in its Info.plist and
  `ACCESS_FINE_LOCATION`, beside `ACCESS_COARSE_LOCATION`, in its Android manifest, then calls
  `recheckPermission()`. A traveller who allowed only an approximate location is read nowhere.
- Background location is an opt-in: `DeviceLocationSource(backgroundUpdates: true)` reads with the
  screen off only where the app declares `location` under `UIBackgroundModes`, and on Android
  `ACCESS_BACKGROUND_LOCATION` or a foreground service of type `location` it runs itself. On iOS
  a voice is heard with the screen off only where the app declares `audio` beside `location`:
  a source started with background updates tells its `onError` a `LocationException` of kind
  `backgroundUndeclared` where the app declares no background location mode, and of kind
  `audioUndeclared` where an iOS app declares no `audio` mode. An app that says nothing aloud
  needs no `audio` mode.
- Each failure of the device's location reader is told to the source's `onError` alone, as a
  `LocationException` whose `kind`, a `LocationExceptionKind`, says which: `noProvider`,
  `permissionRevoked`, `providerDisabled` or `platformFailed`. A position iOS cannot fix yet,
  indoors, is never told, since it keeps trying. With no `onError`, every failure is dropped,
  nothing thrown and nothing in the zone, a debug build writing each to the console once, and a
  change of location access still shows in `subscribe()`.
  `LocationSource.fromStream(positions, onError: ...)` tells its `onError` each position the
  engine refuses and each error on your stream, and reads on.
- Speech is `AVSpeechSynthesizer` on iOS and `TextToSpeech` on Android, whose service query the
  plugin's own manifest declares. A voice names the language it speaks, `language:`, which it
  always takes. `SpeechNavigationVoice(onError: ...)` is told each failure as a
  `SpeechException` whose `kind`, a `SpeechExceptionKind`, says which: `engineUnavailable`, once,
  where Android's speech engine did not start, and `audioRefused` for each sentence whose audio
  the platform refused, which iOS does in the background without `audio` and while a call holds
  the audio, and which is said all the same.

The repository's `README.md`, at <https://github.com/mountaya/sdk-dart>, documents navigation in
full, and the map that draws it.

## Licence

Published under the Mountaya SDK License, version 1.0, in [LICENSE](LICENSE), with a French
translation in [LICENCE.fr.txt](LICENCE.fr.txt); where the two differ, the English text prevails.
The licence is source-available, not open source: you may read the code and ship it inside your own
application, in conjunction with the Mountaya services and for as long as an agreement with
Mountaya is in force.
