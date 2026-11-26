import 'dart:math' as math;

import '../../camera/rules/compass_bearing.dart';
import '../../corridor/rules/meters_per_degree_mean_sphere.dart';
import '../../units/contracts/slope_unit.dart';
import '../../units/rules/convert_slope.dart';
import '../contracts/slope_aspect.dart';
import '../contracts/terrain_neighbours.dart';

/// The slope and the aspect of the ground at a point at [latitude], in
/// degrees, from [neighbours], the elevations [spacingDegrees] away to its
/// north, south, east and west (`geo.terrain.slope-aspect`).
///
/// It is a central-difference gradient measured on the ground in the degree
/// of the mean sphere, the east-west span shrunk by the cosine of the
/// latitude. The slope is the gradient's magnitude as an angle in degrees. The
/// aspect is the compass bearing of the descent within [0, 360), 0 north and
/// 90 east, and `null` where the four neighbours leave no gradient. Nothing is
/// refused: a neighbour, a latitude or a spacing that is not finite answers
/// what the arithmetic answers, `NaN` for both where a neighbour is `NaN`.
SlopeAspect slopeAspectFromNeighbours(
  TerrainNeighbours neighbours,
  double latitude,
  double spacingDegrees,
) {
  final metersNorth = spacingDegrees * metersPerDegreeMeanSphere;
  final metersEast = metersNorth * math.cos(latitude * (math.pi / 180));
  // The rise per meter going east, and going north.
  final riseEast = (neighbours.east - neighbours.west) / (2 * metersEast);
  final riseNorth = (neighbours.north - neighbours.south) / (2 * metersNorth);
  final slope = convertSlope(
    math.sqrt(riseEast * riseEast + riseNorth * riseNorth),
    SlopeUnit.ratio,
    SlopeUnit.degrees,
  );

  // No gradient is flat ground, which falls in no direction. Read through
  // atan2 it would answer a bearing, since two zeros have an angle there.
  if (riseEast == 0 && riseNorth == 0) {
    return SlopeAspect(slope: slope, aspect: null);
  }

  // atan2(east, north) of the descent is a compass bearing: 0 north, 90 east,
  // clockwise.
  return SlopeAspect(
    slope: slope,
    aspect: compassBearing(math.atan2(-riseEast, -riseNorth) * (180 / math.pi)),
  );
}
