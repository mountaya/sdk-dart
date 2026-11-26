import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'climb_category.dart';

/// One categorized climb on an itinerary's distance axis: the stretch from its
/// foot to its summit, the summit's altitude, its average grade and its
/// category (`geo.profile.climbs`).
///
/// Two are equal where they hold the same numbers and the same category, as
/// every Geo value compares.
@immutable
final class Climb {
  /// A climb from [startKm] to [endKm] at [avgGradePercent], summiting at
  /// [peakElevation], in [category].
  const Climb({
    required this.startKm,
    required this.endKm,
    required this.peakElevation,
    required this.avgGradePercent,
    required this.category,
  });

  /// Where the climb's foot stands, in kilometers from the itinerary's start.
  final double startKm;

  /// Where its summit stands, in kilometers from the itinerary's start.
  final double endKm;

  /// The summit's altitude, in meters.
  final double peakElevation;

  /// The rise over the run from the foot to the summit, in percent.
  final double avgGradePercent;

  /// The category its score reaches.
  final ClimbCategory category;

  @override
  bool operator ==(Object other) =>
      other is Climb &&
      geoEquals(
        [
          other.startKm,
          other.endKm,
          other.peakElevation,
          other.avgGradePercent,
        ],
        [startKm, endKm, peakElevation, avgGradePercent],
      ) &&
      other.category == category;

  @override
  int get hashCode => Object.hash(
    geoHash([startKm, endKm, peakElevation, avgGradePercent]),
    category,
  );

  @override
  String toString() =>
      'Climb(startKm: $startKm, endKm: $endKm, peakElevation: $peakElevation, '
      'avgGradePercent: $avgGradePercent, category: ${category.id})';
}
