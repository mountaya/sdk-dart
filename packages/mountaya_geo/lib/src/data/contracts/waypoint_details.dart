import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_details_contact.dart';
import 'waypoint_details_media.dart';
import 'waypoint_details_property.dart';
import 'waypoint_details_timing.dart';

/// What a waypoint says about the place it marks, as an element shows it: the
/// services it lists, its note, its timing, its contact, its photos and links,
/// and its own fields (`geo.data.itinerary-waypoints`).
///
/// Each member is `null` where the waypoint states nothing of it, and a
/// waypoint that states nothing has no details (`itineraryWaypoints`). Every
/// member keeps the wire's type but the web addresses: a cut-off is a
/// `DateTime` and a planned stop whole seconds, and a website, a booking page,
/// a photo's and a link's address are text, the text the wire sent as the
/// client's `Url` keeps it (`WaypointDetailsContact`), and a card anchors one
/// only where it is a web address. Two are equal where every member is, a
/// text by its code units.
@immutable
final class WaypointDetails {
  /// What a place states, each member `null` where it states none.
  const WaypointDetails({
    this.amenities,
    this.description,
    this.timing,
    this.contact,
    this.media,
    this.properties,
  });

  /// The services the place offers, in the order listed, `null` where it
  /// lists none.
  final List<rest_schema.WaypointAmenity>? amenities;

  /// The waypoint's note, as written.
  final String? description;

  /// When the place is to be reached and how long is spent there.
  final WaypointDetailsTiming? timing;

  /// How the place is reached.
  final WaypointDetailsContact? contact;

  /// The place's photos and links.
  final WaypointDetailsMedia? media;

  /// The waypoint's own fields, in the order they are shown.
  final List<WaypointDetailsProperty>? properties;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetails &&
      geoEquals(other.amenities, amenities) &&
      other.description == description &&
      other.timing == timing &&
      other.contact == contact &&
      other.media == media &&
      geoEquals(other.properties, properties);

  @override
  int get hashCode => Object.hash(
    geoHash(amenities),
    description,
    timing,
    contact,
    media,
    geoHash(properties),
  );

  @override
  String toString() =>
      'WaypointDetails(amenities: $amenities, description: $description, '
      'timing: $timing, contact: $contact, media: $media, '
      'properties: $properties)';
}
