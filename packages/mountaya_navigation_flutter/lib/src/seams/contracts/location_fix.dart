// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A fix the platform reported valid: where the device stands and, where the platform states
/// it, how far from there it may stand.
///
/// Two are equal where they hold the same, as Geo compares its values: each number as the same
/// number, `NaN` the same as `NaN` and 0 another than -0.
final class LocationFix {
  /// Creates a fix at [position], `[longitude, latitude]` in degrees, within [accuracyMeters].
  const LocationFix({required this.position, this.accuracyMeters});

  /// Where the device stands, `[longitude, latitude]` in degrees, as `setPosition` reads a
  /// position.
  final List<double> position;

  /// How far from [position] the device may stand, in meters, or null where the platform states
  /// nothing.
  final double? accuracyMeters;

  @override
  bool operator ==(Object other) =>
      other is LocationFix &&
      geoEquals(other.position, position) &&
      geoEquals(other.accuracyMeters, accuracyMeters);

  @override
  int get hashCode => Object.hash(geoHash(position), geoHash(accuracyMeters));

  @override
  String toString() =>
      'LocationFix(position: $position, accuracyMeters: $accuracyMeters)';
}
