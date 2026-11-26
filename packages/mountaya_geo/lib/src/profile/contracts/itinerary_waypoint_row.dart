import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'itinerary_waypoint_row_metrics.dart';
import 'profile_place.dart';
import 'profile_span.dart';

/// One row of a waypoint table: a pass of a place, and the stretch that reaches
/// it from the row before (`geo.profile.waypoint-rows`).
///
/// Its key is unique per row, so a loop passing a place twice lists it twice.
///
/// Two are equal where they hold the same key, written alike, the same place
/// and the same numbers, as every Geo value compares.
@immutable
final class ItineraryWaypointRow implements ProfileSpan<ItineraryWaypointRow> {
  /// The row [key] listing [place], reached from [from] at [to].
  const ItineraryWaypointRow({
    required this.key,
    required this.place,
    required this.index,
    required this.from,
    required this.to,
    required this.metrics,
  });

  /// An identifier unique per row: `id#pass`, counting the place's passes from
  /// zero.
  final String key;

  /// The place the row lists, with its id, name, colour, glyph and details.
  final ProfilePlace place;

  /// The row's place in the table, from zero.
  final int index;

  /// Where the stretch reaching the place starts, where the row before
  /// stands, in meters.
  @override
  final double from;

  /// Where the place stands, in meters.
  @override
  final double to;

  /// The row's figures.
  final ItineraryWaypointRowMetrics metrics;

  @override
  ItineraryWaypointRow spanning(double from, double to) => ItineraryWaypointRow(
    key: key,
    place: place,
    index: index,
    from: from,
    to: to,
    metrics: metrics,
  );

  @override
  bool operator ==(Object other) =>
      other is ItineraryWaypointRow &&
      other.key == key &&
      other.place == place &&
      other.index == index &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to) &&
      other.metrics == metrics;

  @override
  int get hashCode =>
      Object.hash(key, place, index, geoHash(from), geoHash(to), metrics);

  @override
  String toString() =>
      'ItineraryWaypointRow($key, place: ${place.id}, index: $index, '
      'from: $from, to: $to, metrics: $metrics)';
}
