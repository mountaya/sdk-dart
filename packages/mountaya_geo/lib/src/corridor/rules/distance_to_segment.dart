import '../../camera/rules/names_place.dart';
import 'planar_foot.dart';

/// The shortest distance from [point] to the segment from [start] to [end],
/// in the plane of the positions as written (`geo.corridor.distance-to-segment`).
///
/// Their longitudes and latitudes are read as plain coordinates, so the
/// answer is in degrees, with no cosine and no wrap: the planar measure a
/// corridor test over a small span is. A degenerate segment, its two ends one
/// vertex, answers the distance to that vertex. The distance on the ground in
/// meters is `metersToRoute`. A position that names no place answers `NaN`.
double distanceToSegment(
  List<double> point,
  List<double> start,
  List<double> end,
) {
  if (!namesPlace(point) || !namesPlace(start) || !namesPlace(end)) {
    return double.nan;
  }
  return planarFoot(
    point[0],
    point[1],
    start[0],
    start[1],
    end[0],
    end[1],
  ).distance;
}
