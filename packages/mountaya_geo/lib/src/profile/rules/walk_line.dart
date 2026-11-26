import 'package:mountaya_client/mountaya_client.dart';

/// Whether [position] names a place: it states a longitude and a latitude,
/// its first two values, and both are finite numbers.
///
/// An altitude is no part of the place, so a position with none still names
/// one. A position written short, or with a longitude or a latitude that is
/// `NaN` or infinite, names none.
bool namesPlace(List<double> position) =>
    position.length >= 2 && position[0].isFinite && position[1].isFinite;

/// The lines [geometry] holds, in the order it writes them, each a list of
/// positions.
///
/// A LineString is one line and each line of a MultiLineString is one, a
/// GeometryCollection holds the lines of what it holds at any depth, and a
/// point, a MultiPoint (a directions segment's vias) or a polygon is no line.
/// No geometry holds none.
List<List<List<double>>> linesOf(GeoJsonGeometry? geometry) =>
    switch (geometry) {
      null => const [],
      GeoJsonLineString(:final coordinates) => [coordinates],
      GeoJsonMultiLineString(:final coordinates) => coordinates,
      GeoJsonGeometryCollection(:final geometries) => [
        for (final member in geometries) ...linesOf(member),
      ],
      GeoJsonPoint() ||
      GeoJsonMultiPoint() ||
      GeoJsonPolygon() ||
      GeoJsonMultiPolygon() => const [],
    };

/// Walks [line] from the distance [start], adding [legLength] of each leg
/// between two vertices that name a place, and answers the distance at its
/// last vertex.
///
/// [visit] is told every vertex in order, with the distance it stands at: a
/// vertex that names no place is told as `null`, standing at the distance of
/// the last that did, and the leg after it is measured from that one. A line
/// is walked on its own: the jump from the end of one line to the start of the
/// next costs nothing, because a caller walks the next from the distance this
/// one answers.
double walkLine(
  List<List<double>> line,
  double start,
  double Function(List<double> from, List<double> to) legLength, [
  void Function(double distance, List<double>? vertex, int index)? visit,
]) {
  var distance = start;
  List<double>? previous;
  for (var index = 0; index < line.length; index++) {
    final vertex = line[index];
    if (!namesPlace(vertex)) {
      visit?.call(distance, null, index);
      continue;
    }
    if (previous case final from?) distance += legLength(from, vertex);
    previous = vertex;
    visit?.call(distance, vertex, index);
  }
  return distance;
}
