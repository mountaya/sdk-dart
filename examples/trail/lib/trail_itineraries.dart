/// Where Trail's itineraries come from, and what it keeps of each.
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// Where the demo itinerary is bundled: a byte-identical copy of the contract's
/// `sdk/trail/itinerary.json`.
const String demoItineraryAsset = 'assets/itinerary.json';

/// The id of the map source and layer the itinerary is drawn with.
const String itinerarySource = 'trail-itinerary';

/// The colour a segment that states none is drawn in.
const String _segmentFallbackColor = '#2f80ed';

// trail: trail.itinerary
/// What Trail draws of [itinerary] on the map: its segments as one GeoJSON [source], each segment
/// its own feature carrying its colour, the line [layer] that draws them in those colours, ranked
/// where the layer registry ranks an itinerary's line, and a marker on each of its places that
/// stands at a point.
({MapSource source, MapLayer layer, List<MapMarker> markers}) itineraryDrawing(
  rest_schema.ItineraryWithDetails itinerary,
) => (
  source: MapSource.geoJson(
    id: itinerarySource,
    data: GeoJsonFeatureCollection([
      for (final segment in itinerary.segments)
        GeoJsonFeature(
          geometry: segment.geojson,
          properties: {'color': segment.color ?? _segmentFallbackColor},
        ),
    ]),
  ),
  layer: MapLayer(
    id: itinerarySource,
    type: tile_schema.TileLayerType.line,
    source: itinerarySource,
    rank: LayerRank.itineraryLine.rank,
    paint: const {
      'line-color': ['get', 'color'],
      'line-width': 5,
    },
    layout: const {'line-cap': 'round', 'line-join': 'round'},
  ),
  markers: [
    for (final waypoint in itinerary.waypoints)
      if (waypoint.geojson case GeoJsonPoint(
        :final coordinates,
      ) when coordinates.length >= 2)
        MapMarker(
          id: 'trail-${waypoint.id}',
          position: [coordinates[0], coordinates[1]],
          label: waypoint.name,
        ),
  ],
);

/// The source Trail's one `ItineraryResourceCache` reads through, and the itineraries it answered,
/// which the map draws and the navigation follows.
///
/// It answers the demo itinerary for its own id, which needs no network, and reads any other with
/// `getItinerary` through the client, which needs the publishable key. The screen makes one and
/// reads from it; it holds no state of the screen's.
final class TrailItineraries {
  /// The itineraries [client] reads, `null` where no publishable key is set, beside the demo the
  /// app's bundle holds, which it starts reading at once.
  TrailItineraries(this._client) : demo = _readDemo();

  final Mountaya? _client;

  /// Each itinerary answered, by its id, as it was answered last.
  final Map<String, rest_schema.ItineraryWithDetails> _answered = {};

  // trail: trail.itinerary
  /// The demo itinerary, the app's copy of the contract's `sdk/trail/itinerary.json`, decoded as
  /// the `ItineraryWithDetails` it is.
  final Future<rest_schema.ItineraryWithDetails> demo;

  /// Reads the itinerary of [id], the one function the cache reads an itinerary through: the demo
  /// for its own id, and any other with `getItinerary` in [surface], which needs the publishable
  /// key and fails with a [StateError] where none is set.
  Future<rest_schema.ItineraryWithDetails> read(
    String id,
    rest_schema.ReadSurface? surface,
  ) async {
    final shown = await demo;
    if (id == shown.id) return _answered[id] = shown;
    final client = _client;
    if (client == null) {
      throw StateError('Trail reads a published itinerary with a key alone.');
    }
    final read = await client.studio.itineraries.getItinerary(
      itinerary_id: id,
      query: rest_schema.GetItineraryQuery(surface: surface),
    );
    return _answered[id] = read.data;
  }

  /// The itinerary of [id] as it was answered last, or `null` before it was read.
  rest_schema.ItineraryWithDetails? held(String id) => _answered[id];

  // trail: trail.navigation
  /// The route Start follows: the whole itinerary of [id], its segments joined end to end by
  /// `readItineraryRoute`, each waypoint passed on the way a `waypoint` maneuver.
  Future<NavigationRoute> route(String id, AbortSignal signal) async {
    final itinerary = _answered[id] ?? await read(id, null);
    return readItineraryRoute(
          itinerary.segments,
          waypoints: itinerary.waypoints,
        ) ??
        (throw StateError('The itinerary holds no line to follow.'));
  }

  static Future<rest_schema.ItineraryWithDetails> _readDemo() async =>
      rest_schema.ItineraryWithDetails.fromJson(
        jsonDecode(await rootBundle.loadString(demoItineraryAsset)),
      );
}
