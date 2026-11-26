import '../contracts/placed_line.dart';
import 'cumulative_meters.dart';
import 'position_along.dart';

/// The position [meters] along [line], `[longitude, latitude]` in degrees
/// (`geo.camera.route-geometry`).
///
/// It is interpolated between the two vertices whose `cumulativeMeters`
/// bracket it, in proportion to the distance between them. A distance at or
/// under 0 is the first vertex, and one at or past the line's length the
/// last. A leg is interpolated the short way round, as its length is
/// measured: on a leg written 179.9 then -179.9 the position halfway is on the
/// antimeridian, never on the prime meridian the two numbers average to. Its
/// longitude continues from the leg's first vertex, past 180 where the leg
/// crosses eastward and below -180 where it crosses westward, which a renderer
/// reads as the same place and `wrapLongitude` brings back.
///
/// A vertex that names no place is bridged, and an altitude is not carried
/// into the answer. A line with no vertex that names a place, and a distance
/// that is `NaN`, answer `[NaN, NaN]`, a position that names no place.
///
/// Each call measures [line]: a walk that places position after position on
/// one route reads the measurement the route keeps from when it was followed.
List<double> positionAtMeters(List<List<double>> line, double meters) {
  if (meters.isNaN) return [double.nan, double.nan];
  return positionAlong(PlacedLine.of(line, cumulativeMeters(line)), meters);
}
