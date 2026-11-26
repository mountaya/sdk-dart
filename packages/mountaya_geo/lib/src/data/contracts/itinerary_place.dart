import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_details.dart';

/// A waypoint of an itinerary as an element draws it: where it stands, its
/// name, its colour, the glyph it is pinned with, and what it says about the
/// place it marks (`geo.data.itinerary-waypoints`).
///
/// An itinerary's places are `itineraryWaypoints`.
///
/// A place marks an itinerary where a leg divides it: it is a pin on a
/// profile's curve and a name under its axis, placed by its point, since a
/// waypoint's `position` is the API's ordinal and states no distance
/// (`resolveWaypoints`). Its name, its colour and its glyph are carried as the
/// wire states them. Two are equal where they hold the same texts, the same
/// position, each number as the same number, and the same details, as every
/// Geo value compares.
@immutable
final class ItineraryPlace {
  /// The waypoint [id] standing at [lngLat].
  const ItineraryPlace({
    required this.id,
    required this.lngLat,
    this.name,
    this.color,
    this.glyph,
    this.details,
  });

  /// The waypoint's own id.
  final String id;

  /// Where the place stands, `[longitude, latitude]` in degrees, with no
  /// altitude.
  final List<double> lngLat;

  /// The place's name, `null` for a bare marker, which has none.
  final String? name;

  /// The colour the place is pinned in, painted as given, `null` where it
  /// states none.
  final String? color;

  /// The icon the place is pinned with, which names a glyph of the set it is
  /// drawn from, `null` where it states none.
  final rest_schema.WaypointIcon? glyph;

  /// What the waypoint says about the place, `null` where it says nothing.
  final WaypointDetails? details;

  @override
  bool operator ==(Object other) =>
      other is ItineraryPlace &&
      other.id == id &&
      geoEquals(other.lngLat, lngLat) &&
      other.name == name &&
      other.color == color &&
      other.glyph == glyph &&
      other.details == details;

  @override
  int get hashCode =>
      Object.hash(id, geoHash(lngLat), name, color, glyph, details);

  @override
  String toString() =>
      'ItineraryPlace($id, $lngLat, name: $name, color: $color, '
      'glyph: $glyph, details: $details)';
}
