import 'package:meta/meta.dart';

import '../contracts/route_geometry.dart';
import 'cumulative_meters.dart';

/// The distance covered on the ground to reach each vertex of [route]'s line,
/// in meters: the itinerary's distance axis read at the route's vertices, one
/// distance per vertex, ascending (`geo.camera.ground-meters`).
///
/// A flight charges every leg of its line, the leg that joins two lines
/// included, since the camera travels it. The ground charges nothing for the
/// leg that reaches a jump, so the vertex a jump lands on stands at the
/// distance of the vertex it left. A route with no jump answers its
/// `cumulativeMeters`, and a jump at an index the line has no leg to, zero,
/// under it or past the line's last vertex, is no jump.
///
/// It is Geo's own, the axis the camera's own rules read, and no library a
/// consumer imports publishes it, as neither native SDK does.
@internal
List<double> groundMeters(RouteGeometry route) {
  final cumulative = cumulativeMeters(route.line);
  final jumps = {
    for (final jump in route.jumps)
      if (jump >= 1 && jump < cumulative.length) jump,
  };
  final ground = <double>[];
  var jumped = 0.0;
  for (var index = 0; index < cumulative.length; index++) {
    if (jumps.contains(index)) {
      jumped += cumulative[index] - cumulative[index - 1];
    }
    ground.add(cumulative[index] - jumped);
  }
  return ground;
}
