import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The one route a fly-through follows: the line its camera flies, the
/// ground's elevation under each vertex where every vertex carries one, and
/// the vertices it jumps to (`geo.camera.itinerary-route`).
///
/// Two routes are the same route by what they hold, never by identity: every
/// vertex, every elevation and every jump, in order, each value the same
/// number, `NaN` the same as `NaN` and 0 another than -0
/// (`geo.camera.route-content`). A fresh copy is the same route and an edited
/// one is another, and a route stating no list is the same as one stating an
/// empty one.
@immutable
final class RouteGeometry {
  /// A route flying [line], with its [elevations] and its [jumps].
  const RouteGeometry({
    required this.line,
    this.elevations = const [],
    this.jumps = const [],
  });

  /// The vertices the camera flies through, in order, each
  /// `[longitude, latitude]` in degrees.
  final List<List<double>> line;

  /// The ground's elevation under each vertex of [line], in meters, one per
  /// vertex; empty where the route states none, which is where some vertex
  /// carries none.
  final List<double> elevations;

  /// The index in [line] of each vertex a jump lands on, ascending: the first
  /// vertex of each line after the first, which the camera flies to while the
  /// distance a reader is told charges nothing for the leg.
  ///
  /// Empty where the route states none.
  final List<int> jumps;

  @override
  bool operator ==(Object other) =>
      other is RouteGeometry &&
      geoEquals(other.line, line) &&
      geoEquals(other.elevations, elevations) &&
      geoEquals(other.jumps, jumps);

  @override
  int get hashCode =>
      Object.hash(geoHash(line), geoHash(elevations), geoHash(jumps));

  @override
  String toString() =>
      'RouteGeometry(line: $line, elevations: $elevations, jumps: $jumps)';
}
