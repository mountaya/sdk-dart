import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'itinerary_segment_row_metrics.dart';
import 'profile_span.dart';

/// One leg of an itinerary as its table states it, and as a chip under its
/// profile states it (`geo.profile.segment-rows`): its key, its own id and the
/// members it stands for, its name and colour, its place in the table, the
/// stretch of the distance axis it spans, and its figures.
///
/// Its span is always read off its own geometry and never stated, since it is
/// what a sparkline lights and a map emphasises: a leg whose stored distance
/// differs from its geometry's prints the server's figure and still lights its
/// own stretch. Two are equal where they hold the same texts, written alike,
/// and the same numbers, as every Geo value compares.
@immutable
final class ItinerarySegmentRow implements ProfileSpan<ItinerarySegmentRow> {
  /// The row [key] of the leg [id], spanning [from] to [to].
  const ItinerarySegmentRow({
    required this.key,
    required this.id,
    required this.name,
    required this.index,
    required this.from,
    required this.to,
    required this.metrics,
    this.memberIds = const [],
    this.color,
  });

  /// The row's key, the leg's own id, which a chain holds once.
  final String key;

  /// The leg's own id, as its leg states it.
  final String id;

  /// The ids of the segments a collapsed group stands for, and empty for a
  /// leg that stands for itself alone.
  final List<String> memberIds;

  /// The leg's name, empty where it has none.
  final String name;

  /// The leg's colour, painted as given, `null` where it states none.
  final String? color;

  /// The row's place in the table, from zero.
  final int index;

  /// Where the leg starts on the distance axis, in meters.
  @override
  final double from;

  /// Where the leg ends on the distance axis, in meters.
  @override
  final double to;

  /// The leg's figures, stated over derived, with the running totals.
  final ItinerarySegmentRowMetrics metrics;

  @override
  ItinerarySegmentRow spanning(double from, double to) => ItinerarySegmentRow(
    key: key,
    id: id,
    name: name,
    index: index,
    from: from,
    to: to,
    metrics: metrics,
    memberIds: memberIds,
    color: color,
  );

  @override
  bool operator ==(Object other) =>
      other is ItinerarySegmentRow &&
      other.key == key &&
      other.id == id &&
      geoEquals(other.memberIds, memberIds) &&
      other.name == name &&
      other.color == color &&
      other.index == index &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to) &&
      other.metrics == metrics;

  @override
  int get hashCode => Object.hash(
    key,
    id,
    geoHash(memberIds),
    name,
    color,
    index,
    geoHash(from),
    geoHash(to),
    metrics,
  );

  @override
  String toString() =>
      'ItinerarySegmentRow($key, id: $id, memberIds: $memberIds, '
      'name: $name, color: $color, index: $index, from: $from, to: $to, '
      'metrics: $metrics)';
}
