import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// A stretch's altitude band, its lowest and its highest altitude in meters
/// above sea level, as a segment table states it where both are known
/// (`geo.profile.segment-table-cells`) and `formatAltitudeRange` writes it.
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class AltitudeRange {
  /// The band from [min] to [max].
  const AltitudeRange({required this.min, required this.max});

  /// The lowest altitude, in meters above sea level.
  final double min;

  /// The highest altitude, in meters above sea level.
  final double max;

  @override
  bool operator ==(Object other) =>
      other is AltitudeRange &&
      geoEquals(other.min, min) &&
      geoEquals(other.max, max);

  @override
  int get hashCode => Object.hash(geoHash(min), geoHash(max));

  @override
  String toString() => 'AltitudeRange($min, $max)';
}
