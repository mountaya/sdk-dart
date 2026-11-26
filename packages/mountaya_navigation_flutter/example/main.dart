/// A route followed with the device's location and a voice, as the package's README writes it:
/// the engine, the route it asks your client for, and the seams it reads and speaks through, each
/// closed by the app that made it.
library;

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

Future<void> main() async {
  // The seams speak to the platform, which Flutter's binding opens.
  WidgetsFlutterBinding.ensureInitialized();
  final mountaya = Mountaya(
    credential: .publishable(
      key: 'pk_live_0a1b',
      sessionToken: const .value('sess_2c3d'),
    ),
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
}
