import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One labelled stop of a distance axis: its value in the reader's distance
/// unit, its position in meters, and the fraction digits its label needs for
/// neighbouring stops to read as different numbers
/// (`geo.profile.distance-ticks`).
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class DistanceTick {
  /// A stop of [value] in the display unit, standing at [meters], labelled
  /// with [fractionDigits] fraction digits.
  const DistanceTick({
    required this.value,
    required this.meters,
    required this.fractionDigits,
  });

  /// The stop in the display unit, kilometers or miles, on the 1, 2, 5
  /// lattice.
  final double value;

  /// The stop in meters from the itinerary's start, where a chart places it.
  final double meters;

  /// The fraction digits the label is written with, never under 0.
  final int fractionDigits;

  @override
  bool operator ==(Object other) =>
      other is DistanceTick &&
      geoEquals(other.value, value) &&
      geoEquals(other.meters, meters) &&
      other.fractionDigits == fractionDigits;

  @override
  int get hashCode =>
      Object.hash(geoHash(value), geoHash(meters), fractionDigits);

  @override
  String toString() =>
      'DistanceTick(value: $value, meters: $meters, '
      'fractionDigits: $fractionDigits)';
}
