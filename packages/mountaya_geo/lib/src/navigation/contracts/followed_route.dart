import 'package:meta/meta.dart';

import '../../camera/contracts/placed_line.dart';
import '../../geodesy/rules/geo_equals.dart';
import 'navigation_step.dart';

/// A route as a traveller follows it: its geometry, and the steps that cover
/// it once, in travel order, which are the route's own or, for a route with
/// none, a departure and an arrival (`geo.navigation.stepless-route`).
///
/// It is built by `followedRouteOf` alone, so its steps always tile its line
/// and hold one step at the least, which every reading of a position along it
/// relies on, and its line is measured once, when it is followed, rather than
/// at every position read along it. Two are equal where every vertex and every
/// step are, each figure as the same number, `NaN` the same as `NaN` and 0
/// another than -0; one route is equal to itself without a vertex compared,
/// so a state that holds the route it held compares nothing more.
@immutable
final class FollowedRoute {
  /// The route followed over [line] by [steps], which tile it, [measured]
  /// the line's `cumulativeMeters`; built by `followedRouteOf`, which
  /// measures the line once for the steps it builds and the route alike.
  @internal
  FollowedRoute({
    required this.line,
    required this.steps,
    required this.measured,
  }) : placed = PlacedLine.of(line, measured);

  /// The route's geometry, as its source answered it: the index basis of its
  /// steps.
  final List<List<double>> line;

  /// The steps followed, in travel order, covering the geometry once.
  final List<NavigationStep> steps;

  /// The distance along [line] to each of its vertices, its
  /// `cumulativeMeters`, measured once: the lengths every reading along the
  /// route stands on, progress and guidance alike, so none measures the line
  /// again.
  final List<double> measured;

  /// The vertices of [line] that name a place, each at its distance in
  /// [measured], held unboxed when the route is followed: what a reading of a
  /// position walks, stretch by stretch, and what a replay finds each of its
  /// positions in, so neither reads a list per vertex nor measures the line
  /// again.
  @internal
  final PlacedLine placed;

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      other is FollowedRoute &&
          geoEquals(other.line, line) &&
          geoEquals(other.steps, steps);

  @override
  int get hashCode => Object.hash(geoHash(line), geoHash(steps));

  @override
  String toString() => 'FollowedRoute(line: $line, steps: $steps)';
}
