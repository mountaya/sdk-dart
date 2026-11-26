import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// Where a scrub stands, as the stat strip reads it
/// (`geo.profile.stat-strip`): the distance and the altitude of the sample
/// the cursor stands on, and the grade there.
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class StatStripCursor {
  /// A cursor on the sample [distance] meters along, at [elevation].
  const StatStripCursor({
    required this.distance,
    required this.elevation,
    this.grade,
  });

  /// The meters from the start of the itinerary of the sample the cursor
  /// stands on.
  final double distance;

  /// That sample's altitude, in meters above sea level.
  final double elevation;

  /// The grade there, in degrees, `null` where none reads.
  final double? grade;

  @override
  bool operator ==(Object other) =>
      other is StatStripCursor &&
      geoEquals(other.distance, distance) &&
      geoEquals(other.elevation, elevation) &&
      geoEquals(other.grade, grade);

  @override
  int get hashCode =>
      Object.hash(geoHash(distance), geoHash(elevation), geoHash(grade));

  @override
  String toString() => 'StatStripCursor($distance, $elevation, grade: $grade)';
}
