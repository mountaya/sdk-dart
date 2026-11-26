import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../data/contracts/itinerary_place.dart';
import '../../data/contracts/waypoint_details.dart';
import 'itinerary_segment_row_metrics.dart';
import 'profile_waypoint.dart';
import 'profile_waypoint_at_position.dart';

/// A place an element marks on an itinerary's profile and lists in its waypoint
/// table: where it stands, given on the ground or at a distance on the axis,
/// its name, colour and glyph, whether it divides the itinerary and is pinned
/// on the curve, the figures stated for the stretch that reaches it, and what
/// it says about itself (`geo.profile.curve-placement`,
/// `geo.profile.waypoint-rows`).
///
/// An itinerary's own places are its `ItineraryPlace`s, each read through
/// [ProfilePlace.of].
///
/// Two are equal where they hold the same placement, texts written alike, the
/// same flags and the same figures and details, as every Geo value compares.
@immutable
final class ProfilePlace {
  /// The place standing at [placement].
  const ProfilePlace({
    required this.placement,
    this.name,
    this.color,
    this.glyph,
    this.divides,
    this.isPinned = true,
    this.metrics,
    this.details,
  });

  /// The place an itinerary's waypoint marks, at its position, with its name,
  /// colour, glyph and details.
  ProfilePlace.of(ItineraryPlace place)
    : this(
        placement: ProfileWaypointAtPosition(
          id: place.id,
          position: place.lngLat,
        ),
        name: place.name,
        color: place.color,
        glyph: place.glyph,
        details: place.details,
      );

  /// Where the place stands and its id: at a position, at every close pass of
  /// the line, or at a distance on the axis (`resolveWaypoints`).
  final ProfileWaypoint placement;

  /// The place's name, `null` for a bare marker.
  final String? name;

  /// The colour the place is pinned in, painted as given, `null` for the
  /// profile's own.
  final String? color;

  /// The glyph the place is pinned with, `null` where it names none.
  final rest_schema.WaypointIcon? glyph;

  /// Whether the place ends a section of the itinerary, its name under the
  /// axis, `null` to read as [dividesRoute] reads it.
  final bool? divides;

  /// Whether a pin stands for the place on the curve.
  final bool isPinned;

  /// The figures stated for the stretch that reaches the place, which a
  /// waypoint row states over the ones the itinerary's geometry reads on its
  /// primary pass, where the place divides the itinerary
  /// (`itineraryWaypointRows`).
  final ItinerarySegmentRowMetrics? metrics;

  /// What the place says about itself, `null` where it says nothing.
  final WaypointDetails? details;

  /// The place's own id, which its placements are keyed by.
  String get id => placement.id;

  /// The instant by which the place must be left, as its [details] state it,
  /// `null` where it publishes no cut-off.
  ///
  /// It is carried unwritten, since writing it needs a time zone only the
  /// caller holds. It is Geo's own read, as `placeOnCurve` carries it into a
  /// `CurveCutoff`, whose `cutoffAt` an element reads.
  @internal
  DateTime? get cutoffAt => details?.timing?.cutoffAt;

  /// Whether the place ends a section of the itinerary: as [divides] states,
  /// and where it states nothing, whether it has a name, since a named place
  /// ends a section and a bare marker is decoration.
  bool get dividesRoute => divides ?? (name != null);

  @override
  bool operator ==(Object other) =>
      other is ProfilePlace &&
      other.placement == placement &&
      other.name == name &&
      other.color == color &&
      other.glyph == glyph &&
      other.divides == divides &&
      other.isPinned == isPinned &&
      other.metrics == metrics &&
      other.details == details;

  @override
  int get hashCode => Object.hash(
    placement,
    name,
    color,
    glyph,
    divides,
    isPinned,
    metrics,
    details,
  );

  @override
  String toString() =>
      'ProfilePlace(placement: $placement, name: $name, color: $color, glyph: $glyph, '
      'divides: $divides, isPinned: $isPinned, metrics: $metrics, '
      'details: $details)';
}
