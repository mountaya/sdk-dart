import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'navigation_step.dart';

/// A route as its source answers it: the geometry to follow, its steps as an
/// adapter read them, and the route's own estimate of its duration.
///
/// A host's `NavigationRouteSource` answers one, built from the Data API's
/// `directions` or from a saved itinerary's segment, its steps read by
/// `readDirectionsSteps` or `readItineraryDirectionsSteps`; an engine follows
/// it as `followedRouteOf` answers it.
///
/// ```dart
/// if (directions.geometry case LineString(coordinates: final line)) {
///   return NavigationRoute(
///     line: line,
///     steps: readDirectionsSteps(
///       directions.steps,
///       coordinateCount: line.length,
///     ).steps,
///     duration: directions.duration,
///   );
/// }
/// ```
///
/// Two are equal where every vertex, every step and the duration are, each
/// figure as the same number, `NaN` the same as `NaN` and 0 another than -0.
@immutable
final class NavigationRoute {
  /// A route over [line], with the [steps] and the [duration] it states, none
  /// by default.
  const NavigationRoute({
    required this.line,
    this.steps = const [],
    this.duration,
  });

  /// The route's geometry, `[longitude, latitude]` vertices in degrees with an
  /// optional altitude, as GeoJSON writes a line: the index basis of its
  /// steps.
  final List<List<double>> line;

  /// The route's steps, in travel order: empty where it has none or its list
  /// was refused.
  final List<NavigationStep> steps;

  /// The route's own estimate of its duration in seconds, or `null` where it
  /// states none.
  final double? duration;

  @override
  bool operator ==(Object other) =>
      other is NavigationRoute &&
      geoEquals(other.line, line) &&
      geoEquals(other.steps, steps) &&
      geoEquals(other.duration, duration);

  @override
  int get hashCode =>
      Object.hash(geoHash(line), geoHash(steps), geoHash(duration));

  @override
  String toString() =>
      'NavigationRoute(line: $line, steps: $steps, duration: $duration)';
}
