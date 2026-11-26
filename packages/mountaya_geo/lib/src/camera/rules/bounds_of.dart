import 'package:mountaya_client/mountaya_client.dart';

import 'names_place.dart';

/// The box `[west, south, east, north]`, in degrees, around every position of
/// [geometries], a collection of any depth flattened first, so a directions
/// segment bounds its vias as well as its line; or `null` where no position
/// names a place (`geo.camera.bounds-of`).
///
/// A longitude is read in two frames, as written and with the western
/// hemisphere turned a turn east, and the box is the narrower of the two: a
/// set as written more than half a turn wide that the turned frame reads
/// narrower, one straddling the antimeridian or a shape cut in two there, is
/// framed across it, its west edge within [-180, 180] and its east edge past
/// 180, as `normalizeBoundingBox` keeps a box. A set whose every position lies
/// on the antimeridian, written as both 180 and -180, keeps its written width.
/// Every other set keeps its longitudes as written.
///
/// A position that names no place bounds nothing, and an altitude is ignored.
/// An edge is the first extreme value met, so of 0 and -0 it is the one
/// written first.
List<double>? boundsOf(List<GeoJsonGeometry> geometries) {
  final extent = _Extent();
  geometries.forEach(extent.cover);
  return extent.box();
}

/// The extremes of the positions met so far, the longitudes in both frames.
final class _Extent {
  double west = double.infinity;
  double east = double.negativeInfinity;
  double turnedWest = double.infinity;
  double turnedEast = double.negativeInfinity;
  double south = double.infinity;
  double north = double.negativeInfinity;

  void cover(GeoJsonGeometry geometry) {
    switch (geometry) {
      case GeoJsonPoint(:final coordinates):
        visit(coordinates);
      case GeoJsonMultiPoint(:final coordinates):
        coordinates.forEach(visit);
      case GeoJsonLineString(:final coordinates):
        coordinates.forEach(visit);
      case GeoJsonMultiLineString(:final coordinates):
        for (final line in coordinates) {
          line.forEach(visit);
        }
      case GeoJsonPolygon(:final coordinates):
        for (final ring in coordinates) {
          ring.forEach(visit);
        }
      case GeoJsonMultiPolygon(:final coordinates):
        for (final polygon in coordinates) {
          for (final ring in polygon) {
            ring.forEach(visit);
          }
        }
      case GeoJsonGeometryCollection(:final geometries):
        geometries.forEach(cover);
    }
  }

  void visit(List<double> position) {
    if (!namesPlace(position)) return;
    final longitude = position[0];
    final latitude = position[1];
    // The western hemisphere a turn east, where a set straddling the
    // antimeridian is one short run.
    final turned = longitude < 0 ? longitude + 360 : longitude;
    if (longitude < west) west = longitude;
    if (longitude > east) east = longitude;
    if (turned < turnedWest) turnedWest = turned;
    if (turned > turnedEast) turnedEast = turned;
    if (latitude < south) south = latitude;
    if (latitude > north) north = latitude;
  }

  List<double>? box() {
    if (south == double.infinity) return null;
    final writtenSpan = east - west;
    final turnedSpan = turnedEast - turnedWest;
    // The turned frame is asked only of a set more than half a turn wide as
    // written, so a turn's rounding never reads a small set the long way
    // round. A turned frame of no width on the antimeridian is a set lying
    // wholly on it, written from both sides, and it keeps its written width.
    final onAntimeridian = turnedSpan == 0 && turnedWest == 180;
    if (writtenSpan > 180 && !onAntimeridian && turnedSpan < writtenSpan) {
      final shift = turnedWest > 180 ? 360.0 : 0.0;
      return [turnedWest - shift, south, turnedEast - shift, north];
    }
    return [west, south, east, north];
  }
}
