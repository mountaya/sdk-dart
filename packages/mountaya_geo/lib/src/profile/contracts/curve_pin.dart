import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_place.dart';

/// One pass of a place pinned on a profile's curve
/// (`geo.profile.curve-placement`): its key, the place, where it stands on the
/// axis and in the plot, and the curve's altitude under it, read on the line
/// between the two samples either side, so a pin stands on the stroke.
///
/// Two are equal where they hold the same key, written alike, the same place
/// and the same numbers, as every Geo value compares.
@immutable
final class CurvePin {
  /// The pass [key] of [place], pinned at [x] and [y] over [altitude].
  const CurvePin({
    required this.key,
    required this.place,
    required this.distance,
    required this.x,
    required this.y,
    required this.altitude,
  });

  /// An identifier unique per pass: `id#pass`, counting the place's passes from
  /// zero.
  final String key;

  /// The place pinned.
  final ProfilePlace place;

  /// The meters from the start of the itinerary.
  final double distance;

  /// How far across the plot the pin stands.
  final double x;

  /// How far down the plot the pin stands, the curve's height at its
  /// distance.
  final double y;

  /// The curve's altitude under the pin, in meters above sea level.
  final double altitude;

  @override
  bool operator ==(Object other) =>
      other is CurvePin &&
      other.key == key &&
      other.place == place &&
      geoEquals(
        [other.distance, other.x, other.y, other.altitude],
        [distance, x, y, altitude],
      );

  @override
  int get hashCode =>
      Object.hash(key, place, geoHash([distance, x, y, altitude]));

  @override
  String toString() =>
      'CurvePin($key, distance: $distance, x: $x, y: $y, '
      'altitude: $altitude)';
}
