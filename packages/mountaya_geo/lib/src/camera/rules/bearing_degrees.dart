import 'dart:math' as math;

import '../../longitude/rules/longitude_delta.dart';
import 'compass_bearing.dart';
import 'names_place.dart';

/// The initial great-circle bearing from one position to another,
/// `[longitude, latitude]` in degrees: the compass heading to set out on,
/// within [0, 360), 0 north and 90 east (`geo.camera.route-geometry`).
///
/// The longitudes are read as angles, the short way round, so a position
/// written 180 and one written -180 are one place. Two positions that are one
/// place have no heading and answer 0. A position that names no place answers
/// `NaN`. An altitude is ignored.
double bearingDegrees(List<double> from, List<double> to) {
  if (!namesPlace(from) || !namesPlace(to)) return double.nan;
  const radiansPerDegree = math.pi / 180;
  final longitudeSpan = longitudeDelta(from[0], to[0]) * radiansPerDegree;
  if (longitudeSpan == 0 && from[1] == to[1]) return 0;
  final latitudeFrom = from[1] * radiansPerDegree;
  final latitudeTo = to[1] * radiansPerDegree;
  final east = math.sin(longitudeSpan) * math.cos(latitudeTo);
  final north =
      math.cos(latitudeFrom) * math.sin(latitudeTo) -
      math.sin(latitudeFrom) * math.cos(latitudeTo) * math.cos(longitudeSpan);
  return compassBearing(math.atan2(east, north) * (180 / math.pi));
}
