import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import '../../profile/contracts/profile_characteristics.dart';
import '../../profile/rules/profile_characteristics.dart';
import '../rules/in_chain_order.dart';
import '../rules/itinerary_geometry.dart';
import '../rules/itinerary_segments.dart';
import '../rules/itinerary_waypoints.dart';
import 'itinerary_leg.dart';
import 'itinerary_place.dart';

/// Every projection of one itinerary an element draws, read from one answer
/// at once: the geometry its profile walks, the figures the server stated,
/// its legs and its waypoints (`geo.data.itinerary-resource`).
///
/// Each is a projection of what `getItinerary` answers, so an element handed
/// an id draws all four from one read, and an app that holds the itinerary
/// already reads them the same way, `ResolvedItinerary(itinerary)`. Every
/// projection reads the segments in chain order: the geometry is
/// `itineraryGeometry`, the figures `profileCharacteristics` over the
/// segments and every waypoint's planned stop, the legs
/// `itinerarySegments` and the waypoints `itineraryWaypoints`. Each is
/// computed once, as the value is built.
///
/// Two are equal where every projection is; the engines showing one answer
/// share one value, which is compared first, so they compare no vertex.
@immutable
final class ResolvedItinerary {
  /// The projections of [itinerary], as the REST API answers it, each read
  /// once.
  factory ResolvedItinerary(rest_schema.ItineraryWithDetails itinerary) {
    final chain = inChainOrder(
      itinerary.segments,
      (segment) => segment.position,
    );
    return ResolvedItinerary._(
      geometry: itineraryGeometry(chain),
      characteristics: profileCharacteristics(
        chain,
        waypoints: itinerary.waypoints,
      ),
      legs: List.unmodifiable(itinerarySegments(chain, itinerary.groups)),
      waypoints: List.unmodifiable(itineraryWaypoints(itinerary.waypoints)),
    );
  }

  const ResolvedItinerary._({
    required this.geometry,
    required this.characteristics,
    required this.legs,
    required this.waypoints,
  });

  /// The one geometry the itinerary's profile walks, its segments' in chain
  /// order, `null` where no segment carries one.
  final GeoJsonGeometry? geometry;

  /// The summary the server's figures fold to: distance, duration, ascent and
  /// descent, the altitude band, the slope range, the planned stops and the
  /// trail difficulty.
  final ProfileCharacteristics characteristics;

  /// The itinerary's legs, a table's rows and a profile's chips.
  final List<ItineraryLeg> legs;

  /// The itinerary's places, the pins on a profile's curve and the names
  /// under its axis.
  final List<ItineraryPlace> waypoints;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolvedItinerary &&
          other.geometry == geometry &&
          other.characteristics == characteristics &&
          geoEquals(other.legs, legs) &&
          geoEquals(other.waypoints, waypoints));

  @override
  int get hashCode =>
      Object.hash(geometry, characteristics, geoHash(legs), geoHash(waypoints));

  @override
  String toString() =>
      'ResolvedItinerary(geometry: $geometry, '
      'characteristics: $characteristics, legs: $legs, '
      'waypoints: $waypoints)';
}
