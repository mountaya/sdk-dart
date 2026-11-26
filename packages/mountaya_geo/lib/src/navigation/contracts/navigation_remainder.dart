import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// What is left of a stretch of a route, to its next maneuver or to its
/// arrival: the measured length, and the time the steps state for it
/// (`geo.navigation.progress`).
///
/// Two are equal where both members are, each as the same number, `NaN` the
/// same as `NaN` and 0 another than -0.
@immutable
final class NavigationRemainder {
  /// A remainder of [distance] meters and [duration] seconds.
  const NavigationRemainder({required this.distance, required this.duration});

  /// The length left, in meters, measured along the route's line.
  final double distance;

  /// The time left in seconds, or `null` where a step it reads states no
  /// duration.
  final double? duration;

  @override
  bool operator ==(Object other) =>
      other is NavigationRemainder &&
      geoEquals(other.distance, distance) &&
      geoEquals(other.duration, duration);

  @override
  int get hashCode => Object.hash(geoHash(distance), geoHash(duration));

  @override
  String toString() =>
      'NavigationRemainder(distance: $distance, duration: $duration)';
}
