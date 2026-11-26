import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_place.dart';

/// One pass of a place that divides an itinerary, named under its profile's
/// distance axis (`geo.profile.curve-placement`): its key, the place, where it
/// stands on the axis and across the plot, and how far down the plot the
/// curve stands there, where a drop line from its name ends, `null` where the
/// series has no sample.
///
/// Two are equal where they hold the same key, written alike, the same place
/// and the same numbers, as every Geo value compares.
@immutable
final class CurveDivider {
  /// The pass [key] of [place], named at [x] over the curve's [y].
  const CurveDivider({
    required this.key,
    required this.place,
    required this.distance,
    required this.x,
    required this.y,
  });

  /// An identifier unique per pass: `id#pass`, counting the place's passes from
  /// zero.
  final String key;

  /// The place named.
  final ProfilePlace place;

  /// The meters from the start of the itinerary.
  final double distance;

  /// How far across the plot the name stands.
  final double x;

  /// How far down the plot the curve stands at the divider's distance, `null`
  /// with no sample.
  final double? y;

  /// The name written under the axis, the place's, or empty for a place with
  /// none.
  String get name => place.name ?? '';

  @override
  bool operator ==(Object other) =>
      other is CurveDivider &&
      other.key == key &&
      other.place == place &&
      geoEquals([other.distance, other.x, other.y], [distance, x, y]);

  @override
  int get hashCode => Object.hash(key, place, geoHash([distance, x, y]));

  @override
  String toString() => 'CurveDivider($key, distance: $distance, x: $x, y: $y)';
}
