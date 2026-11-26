import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The elevation range a profile's curve is drawn against, in meters above
/// sea level: its floor is drawn at the bottom of the plot and its ceiling
/// under its top inset (`geo.profile.plot-scale`, `geo.profile.domain`).
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class ElevationDomain {
  /// The range from [min] to [max].
  const ElevationDomain({required this.min, required this.max});

  /// The floor, in meters above sea level.
  final double min;

  /// The ceiling, in meters above sea level.
  final double max;

  @override
  bool operator ==(Object other) =>
      other is ElevationDomain &&
      geoEquals(other.min, min) &&
      geoEquals(other.max, max);

  @override
  int get hashCode => Object.hash(geoHash(min), geoHash(max));

  @override
  String toString() => 'ElevationDomain($min, $max)';
}
