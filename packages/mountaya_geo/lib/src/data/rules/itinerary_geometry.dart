import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'in_chain_order.dart';

/// The one geometry an itinerary's profile walks: a GeometryCollection of its
/// [segments]' geometries in chain order, by their `position`, two at one
/// position in the order they are listed, each as its segment stores it, a
/// segment with none left out.
///
/// The profile lays every line a geometry holds end to end on one distance
/// axis (`buildElevationSeries`), so an itinerary stored as many legs profiles
/// as one curve, each leg's stretch the length of its own lines. It is `null`
/// where no segment carries a geometry, so a reader draws the empty state a
/// missing itinerary draws, rather than a collection that reads as an
/// itinerary of no length.
GeoJsonGeometry? itineraryGeometry(
  List<rest_schema.ItinerarySegment> segments,
) {
  final geometries = [
    for (final segment in inChainOrder(segments, (s) => s.position))
      ?segment.geojson,
  ];
  return geometries.isEmpty ? null : GeoJsonGeometryCollection(geometries);
}
