import 'package:meta/meta.dart';

import '../../longitude/rules/longitude_delta.dart';
import '../contracts/placed_line.dart';

/// The position [meters] along [placed], `[longitude, latitude]` in degrees,
/// as `positionAtMeters` places it on the line [placed] was made from
/// (`geo.camera.route-geometry`): the one statement of that placement, which
/// `positionAtMeters` reads for a line it is handed and a replay for the route
/// it walks, measured once when the route was followed.
///
/// It is interpolated between the two vertices whose distances bracket it, in
/// proportion to the distance between them, the two found by a binary search
/// over the distances [placed] holds, so a position costs a step per doubling
/// of the line's vertices and no measurement. A distance at or under 0 is the
/// first vertex, and one at or past the line's length the last. A leg is
/// interpolated the short way round, its longitude continuing from the leg's
/// first vertex, as `positionAtMeters` says. A line with no vertex that names
/// a place, and a distance that is `NaN`, answer `[NaN, NaN]`.
@internal
List<double> positionAlong(PlacedLine placed, double meters) {
  final longitudes = placed.longitudes;
  final latitudes = placed.latitudes;
  final distances = placed.meters;
  final last = placed.length - 1;
  if (last < 0 || meters.isNaN) return [double.nan, double.nan];
  final total = distances[last];
  if (meters <= 0 || total == 0) return [longitudes[0], latitudes[0]];
  if (meters >= total) return [longitudes[last], latitudes[last]];

  // The last vertex at or before the distance: distances[low] <= meters <
  // distances[high] holds throughout, so the leg found has a length.
  var low = 0;
  var high = last;
  while (low < high - 1) {
    final middle = (low + high) >> 1;
    if (distances[middle] <= meters) {
      low = middle;
    } else {
      high = middle;
    }
  }
  final ratio = (meters - distances[low]) / (distances[high] - distances[low]);
  return [
    longitudes[low] + longitudeDelta(longitudes[low], longitudes[high]) * ratio,
    latitudes[low] + (latitudes[high] - latitudes[low]) * ratio,
  ];
}
