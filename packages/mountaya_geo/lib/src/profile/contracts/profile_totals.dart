import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The figures of an itinerary, or of one stretch of it, read off its
/// elevation series: its length, the meters it climbs and drops, its altitude
/// band and its steepest grade (`geo.profile.totals`,
/// `geo.profile.range-totals`).
///
/// Every figure but the length is `null` where the series has no sample to
/// read it from, since a 2D itinerary has no ascent. Two are equal where they
/// hold the same numbers, as every Geo value compares.
@immutable
final class ProfileTotals {
  /// The figures of a stretch [distance] meters long.
  const ProfileTotals({
    required this.distance,
    required this.ascent,
    required this.descent,
    required this.elevationMin,
    required this.elevationMax,
    required this.gradeMax,
  });

  /// The length, in meters: the itinerary's, or the stretch's own.
  final double distance;

  /// The meters climbed, rises under the noise threshold left out.
  final double? ascent;

  /// The meters dropped, falls under the noise threshold left out.
  final double? descent;

  /// The lowest altitude, in meters.
  final double? elevationMin;

  /// The highest altitude, in meters.
  final double? elevationMax;

  /// The steepest ascending grade over a run of the grade window, in degrees,
  /// never under 0.
  final double? gradeMax;

  List<double?> get _figures => [
    distance,
    ascent,
    descent,
    elevationMin,
    elevationMax,
    gradeMax,
  ];

  @override
  bool operator ==(Object other) =>
      other is ProfileTotals && geoEquals(other._figures, _figures);

  @override
  int get hashCode => geoHash(_figures);

  @override
  String toString() =>
      'ProfileTotals(distance: $distance, ascent: $ascent, '
      'descent: $descent, elevationMin: $elevationMin, '
      'elevationMax: $elevationMax, gradeMax: $gradeMax)';
}
