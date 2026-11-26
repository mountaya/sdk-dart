import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One leg of an itinerary as an element draws it: a segment, or a listed group
/// of segments collapsed into one, with the figures the server stated for it as
/// its own section (`geo.data.itinerary-segments`).
///
/// A table's rows and a profile's chips are an itinerary's legs,
/// `itinerarySegments`.
///
/// Every figure is the server's, computed once over the full track, and keeps
/// the wire's type: an ascent is an `int`. None is a running total, which the
/// rows of a table accumulate, and none is a difficulty, which a leg does not
/// fold, so a leg states neither. Two are equal where they hold the same
/// texts, the same geometry and the same figures, each number as the same
/// number, as every Geo value compares.
@immutable
final class ItineraryLeg {
  /// The leg [id] named [name].
  const ItineraryLeg({
    required this.id,
    required this.name,
    this.memberIds = const [],
    this.color,
    this.geometry,
    this.sectionDistance,
    this.sectionAscent,
    this.sectionDescent,
    this.duration,
    this.altitudeMin,
    this.altitudeMax,
  });

  /// The segment's own id, or `segmentGroupIdPrefix` then the group's id for
  /// a collapsed group.
  final String id;

  /// The ids of the segments a collapsed group stands for, in chain order, and
  /// empty for a leg that stands for itself alone.
  ///
  /// A map names the segment under its pointer, never the group, so a leg is
  /// matched on its members as well as on its own id.
  final List<String> memberIds;

  /// The segment's name, or the group's.
  final String name;

  /// The segment's colour, or the group's, painted as given, `null` where it
  /// states none.
  final String? color;

  /// The segment's geometry as it stores it, or the lines of a group's
  /// members, `null` where it has none: its span on a profile's axis is the
  /// length of its own lines.
  final GeoJsonGeometry? geometry;

  /// The leg's own distance along the ground, in meters.
  final double? sectionDistance;

  /// The meters the leg climbs.
  final int? sectionAscent;

  /// The meters the leg loses, stated positive, as the wire states it.
  final int? sectionDescent;

  /// The seconds the leg is expected to take.
  final double? duration;

  /// The lowest altitude on the leg, in meters.
  final int? altitudeMin;

  /// The highest altitude on the leg, in meters.
  final int? altitudeMax;

  List<Object?> get _figures => [
    sectionDistance,
    sectionAscent,
    sectionDescent,
    duration,
    altitudeMin,
    altitudeMax,
  ];

  @override
  bool operator ==(Object other) =>
      other is ItineraryLeg &&
      other.id == id &&
      geoEquals(other.memberIds, memberIds) &&
      other.name == name &&
      other.color == color &&
      other.geometry == geometry &&
      geoEquals(other._figures, _figures);

  @override
  int get hashCode => Object.hash(
    id,
    geoHash(memberIds),
    name,
    color,
    geometry,
    geoHash(_figures),
  );

  @override
  String toString() =>
      'ItineraryLeg($id, memberIds: $memberIds, name: $name, color: $color, '
      'geometry: $geometry, sectionDistance: $sectionDistance, '
      'sectionAscent: $sectionAscent, sectionDescent: $sectionDescent, '
      'duration: $duration, altitudeMin: $altitudeMin, '
      'altitudeMax: $altitudeMax)';
}
