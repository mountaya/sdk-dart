/// A map with an itinerary on it and its controls above it, as the package's README draws it, run
/// as an app.
library;

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final mountaya = Mountaya(
    credential: .publishable(key: 'pk_live_0a1b'),
    language: 'fr',
  );
  // An app's State makes the engine and closes it in dispose, since the view
  // never closes it; this one lasts as long as the app.
  final map = MapEngine(mountaya);
  await map.setTerrain();
  await map.setItinerary(
    'itn_4e5f',
    fit: const CameraFit(padding: PixelPadding.all(48)),
  );
  final screen = MountayaScope(
    statement: const ElementsScopeStatement(language: rest_schema.Language.fr),
    child: Stack(
      children: [
        MapView(engine: map),
        MapControls(
          map: map,
          zoom: true,
          compass: true,
          geolocate: true,
          layers: true,
        ),
      ],
    ),
  );
  runApp(
    WidgetsApp(color: const Color(0xff1c7ed6), builder: (context, _) => screen),
  );
}
