import '../../geodesy/rules/haversine_meters.dart';
import '../engines/measure_probe.dart';
import 'names_place.dart';

/// The distance in meters along [line] to each of its vertices,
/// `[longitude, latitude]` in degrees (`geo.camera.route-geometry`).
///
/// It is 0 at the first, and each later one the one before plus the
/// great-circle distance between them, so the last is the line's length: one
/// distance per vertex, ascending. A vertex that names no place keeps its
/// index and stands at the distance of the last vertex that did, 0 before
/// any, and the vertex after it is measured from that one, as every walk of a
/// line reads it. An empty line answers an empty list.
///
/// Each measurement is recorded by the `MeasureProbe` a test holds, and by
/// nothing otherwise.
List<double> cumulativeMeters(List<List<double>> line) {
  MeasureProbe.record(line);
  final distances = <double>[];
  var running = 0.0;
  List<double>? previous;
  for (final vertex in line) {
    if (namesPlace(vertex)) {
      if (previous case final from?) running += haversineMeters(from, vertex);
      previous = vertex;
    }
    distances.add(running);
  }
  return distances;
}
