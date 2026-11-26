/// An app's view of the SDK: the four packages through their public libraries alone, drawn with
/// Flutter's widgets library and no design system (SPEC.md section 7).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import 'sdk.dart';

void main() {
  runApp(const ConsumerApp());
}

/// The app: a map with its controls, and a line of text computed through the pure packages.
class ConsumerApp extends StatefulWidget {
  /// The app, telling [onMapReady] once its map draws its first style.
  const ConsumerApp({super.key, this.onMapReady});

  /// Called once the map has drawn its first style, for a test on a device.
  final VoidCallback? onMapReady;

  @override
  State<ConsumerApp> createState() => _ConsumerAppState();
}

class _ConsumerAppState extends State<ConsumerApp> {
  /// A key that fetches nothing: the map is drawn with no style, so it makes no request.
  final Mountaya _client = Mountaya(
    credential: Credential.publishable(key: 'pk_consumer_build'),
  );
  late final MapEngine _map = MapEngine(_client)
    ..addMarker(
      const MapMarker(
        id: 'summit',
        position: [6.8652, 45.8326],
        label: 'Mont Blanc',
      ),
    );

  @override
  void dispose() {
    _map.close();
    unawaited(_client.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const summit = GeoJsonPoint([6.8652, 45.8326]);
    const refuge = GeoJsonPoint([6.8435, 45.8501]);
    final meters = haversineMeters(
      summit.coordinates,
      refuge.coordinates,
    ).round();
    return WidgetsApp(
      color: const Color(0xff1c7ed6),
      builder: (context, _) => Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) => Stack(
              children: [
                MapView(
                  engine: _map,
                  onReady: (_) => widget.onMapReady?.call(),
                ),
                MapControls(
                  map: _map,
                  zoom: true,
                  compass: true,
                  geolocate: true,
                  preferences: true,
                ),
                Center(child: Text('$meters m')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
