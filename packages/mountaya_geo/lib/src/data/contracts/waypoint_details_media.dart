import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_details_link.dart';
import 'waypoint_details_photo.dart';

/// A place's photos and links, as a waypoint states them
/// (`geo.data.itinerary-waypoints`), each list `null` where it holds none.
///
/// Two are equal where they hold the same photos and the same links, in
/// order.
@immutable
final class WaypointDetailsMedia {
  /// The media of a place, each list `null` where it holds none.
  const WaypointDetailsMedia({this.photos, this.links});

  /// The place's photos, in order.
  final List<WaypointDetailsPhoto>? photos;

  /// The place's links, in order.
  final List<WaypointDetailsLink>? links;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsMedia &&
      geoEquals(other.photos, photos) &&
      geoEquals(other.links, links);

  @override
  int get hashCode => Object.hash(geoHash(photos), geoHash(links));

  @override
  String toString() => 'WaypointDetailsMedia(photos: $photos, links: $links)';
}
