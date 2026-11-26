import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'itinerary_waypoint_row.dart';

/// What a waypoint table filtered by its places' services shows
/// (`geo.profile.amenity-filter`): the services a reader can pick, one chip
/// each, in the order the reader's names for them sort, and the rows a choice
/// of them leaves.
///
/// Two are equal where they offer the same services, in the same order, over
/// the same rows.
@immutable
final class AmenityFilter {
  /// The chips [available] over the rows [shown].
  const AmenityFilter({required this.available, required this.shown});

  /// Each service the places offer, once, sorted by the reader's name for it.
  final List<rest_schema.WaypointAmenity> available;

  /// The rows whose place offers every service picked, in their order.
  final List<ItineraryWaypointRow> shown;

  @override
  bool operator ==(Object other) =>
      other is AmenityFilter &&
      geoEquals(other.available, available) &&
      geoEquals(other.shown, shown);

  @override
  int get hashCode => Object.hash(geoHash(available), geoHash(shown));

  @override
  String toString() => 'AmenityFilter(available: $available, shown: $shown)';
}
