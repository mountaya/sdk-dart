import 'package:mountaya_geo/mountaya_geo.dart' show LayerRank;

import '../contracts/placed_layer.dart';
import '../contracts/point_query.dart';

/// Answers the layers a point [query] asks the renderer about
/// (`map.query.layers`): every layer the map [placed] in a band the query
/// reads that the live style still holds, [isLive], in the order the map
/// placed them, or `null` where none is left, which asks the renderer
/// nothing.
///
/// A map answers for what it drew, never for its base map, whose roads and
/// landuse are no answer to what is here, so a query names the layers it
/// placed: [PointQuery.features] every band, [PointQuery.pois] the points of
/// interest band, [PointQuery.zones] the zones band and
/// [PointQuery.itineraries] the itinerary line and point bands, a layer
/// placed at a rank between two bands being in neither. A renderer refuses a
/// layer its style no longer holds, which happens for a beat as a switch of
/// base map replays the map, so such a layer is left out.
List<String>? queryLayerIds(
  PointQuery query,
  List<PlacedLayer> placed,
  bool Function(String id) isLive,
) {
  final bands = switch (query) {
    PointQuery.features => null,
    PointQuery.pois => [LayerRank.poi],
    PointQuery.zones => [LayerRank.zone],
    PointQuery.itineraries => [
      LayerRank.itineraryLine,
      LayerRank.itineraryPoint,
    ],
  };
  final ids = [
    for (final layer in placed)
      if ((bands == null || bands.any((band) => band.rank == layer.rank)) &&
          isLive(layer.id))
        layer.id,
  ];
  return ids.isEmpty ? null : ids;
}
