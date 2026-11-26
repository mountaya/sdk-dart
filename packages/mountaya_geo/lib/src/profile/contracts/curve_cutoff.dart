import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_place.dart';

/// One pass of a place that publishes a cut-off, marked across a profile
/// (`geo.profile.curve-placement`): its key, the place, where it stands on the
/// axis and across the plot, and the instant by which the place must be left,
/// carried unwritten, since writing it needs a time zone only the caller
/// holds.
///
/// A cut-off needs no height, so one stands on an itinerary with no elevation
/// too. Two are equal where they hold the same key, written alike, the same
/// place, and the same numbers and instant, as every Geo value compares.
@immutable
final class CurveCutoff {
  /// The pass [key] of [place], marked at [x], to be left by [cutoffAt].
  const CurveCutoff({
    required this.key,
    required this.place,
    required this.distance,
    required this.x,
    required this.cutoffAt,
  });

  /// An identifier unique per pass: `id#pass`, counting the place's passes from
  /// zero.
  final String key;

  /// The place marked.
  final ProfilePlace place;

  /// The meters from the start of the itinerary.
  final double distance;

  /// How far across the plot the mark stands.
  final double x;

  /// The instant by which the place must be left.
  final DateTime cutoffAt;

  @override
  bool operator ==(Object other) =>
      other is CurveCutoff &&
      other.key == key &&
      other.place == place &&
      geoEquals([other.distance, other.x], [distance, x]) &&
      other.cutoffAt == cutoffAt;

  @override
  int get hashCode => Object.hash(key, place, geoHash([distance, x]), cutoffAt);

  @override
  String toString() =>
      'CurveCutoff($key, distance: $distance, x: $x, cutoffAt: $cutoffAt)';
}
