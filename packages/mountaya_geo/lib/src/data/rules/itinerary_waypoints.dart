import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/names_place.dart';
import '../contracts/itinerary_place.dart';
import '../contracts/waypoint_details.dart';
import '../contracts/waypoint_details_contact.dart';
import '../contracts/waypoint_details_link.dart';
import '../contracts/waypoint_details_media.dart';
import '../contracts/waypoint_details_photo.dart';
import '../contracts/waypoint_details_property.dart';
import '../contracts/waypoint_details_timing.dart';
import 'in_chain_order.dart';

/// An itinerary's [waypoints] as an element draws them, its places, in chain
/// order, by their `position`, two at one position in the order they are
/// listed (`geo.data.itinerary-waypoints`).
///
/// Each stands at the first point its geometry holds, a Point at any depth of
/// the collections it nests in whose longitude and latitude name a place, read
/// as `[longitude, latitude]` with its altitude left out, and a waypoint whose
/// geometry holds no such point, or that has none, is left out, since there
/// is nowhere to draw it. Its name, its colour and its icon, the glyph it is
/// pinned with, are carried as the wire states them.
///
/// Its details are carried only where a member holds something: the services
/// it lists; its note; its cut-off and its planned stop; each member of its
/// contact the wire states; its photos, each with its caption where it states
/// one, and its links; and its fields in the order they are shown, each with
/// its format where it states one. A web address is the text the wire sent,
/// as the client's `Url` keeps it, an address with no scheme included
/// (`WaypointDetailsContact`). A list left empty, a block left with nothing
/// and details left with nothing read as none.
List<ItineraryPlace> itineraryWaypoints(
  List<rest_schema.ItineraryWaypoint> waypoints,
) => [
  for (final waypoint in inChainOrder(waypoints, (w) => w.position))
    if (_firstPoint(waypoint.geojson) case final lngLat?)
      ItineraryPlace(
        id: waypoint.id,
        lngLat: lngLat,
        name: waypoint.name,
        color: waypoint.color,
        glyph: waypoint.icon,
        details: _detailsOf(waypoint),
      ),
];

/// The first point [geometry] holds whose longitude and latitude name a
/// place, at any depth of the collections it nests in, as
/// `[longitude, latitude]`, or `null` where it holds none.
List<double>? _firstPoint(GeoJsonGeometry? geometry) {
  switch (geometry) {
    case GeoJsonPoint(:final coordinates) when namesPlace(coordinates):
      return List.unmodifiable([coordinates[0], coordinates[1]]);
    case GeoJsonGeometryCollection(:final geometries):
      for (final member in geometries) {
        if (_firstPoint(member) case final point?) return point;
      }
      return null;
    default:
      return null;
  }
}

/// What [waypoint] says about its place, or `null` where it says nothing.
WaypointDetails? _detailsOf(rest_schema.ItineraryWaypoint waypoint) {
  final amenities = waypoint.amenities;
  final timing = _timingOf(waypoint.timing);
  final contact = _contactOf(waypoint.contact);
  final media = _mediaOf(waypoint.media);
  final properties = _propertiesOf(waypoint.properties);
  final saysNothing =
      amenities.isEmpty &&
      waypoint.description == null &&
      timing == null &&
      contact == null &&
      media == null &&
      properties == null;
  if (saysNothing) return null;
  return WaypointDetails(
    amenities: amenities.isEmpty ? null : List.unmodifiable(amenities),
    description: waypoint.description,
    timing: timing,
    contact: contact,
    media: media,
    properties: properties,
  );
}

/// A waypoint's [timing], or `null` where it holds neither a cut-off nor a
/// stop.
WaypointDetailsTiming? _timingOf(rest_schema.WaypointTiming? timing) {
  if (timing == null) return null;
  final cutoffAt = timing.cutoff_at;
  final stopDuration = timing.stop_duration;
  if (cutoffAt == null && stopDuration == null) return null;
  return WaypointDetailsTiming(cutoffAt: cutoffAt, stopDuration: stopDuration);
}

/// A waypoint's [contact], each member the wire states, or `null` where it
/// states none.
WaypointDetailsContact? _contactOf(rest_schema.WaypointContact? contact) {
  if (contact == null) return null;
  final read = WaypointDetailsContact(
    address: contact.address,
    bookingUrl: contact.booking_url?.text,
    email: contact.email,
    openingHours: contact.opening_hours,
    phone: contact.phone,
    website: contact.website?.text,
  );
  return read == const WaypointDetailsContact() ? null : read;
}

/// A waypoint's photos and links, each list `null` where it holds none, or
/// `null` where both are.
WaypointDetailsMedia? _mediaOf(rest_schema.WaypointMedia? media) {
  if (media == null) return null;
  final photos = [
    for (final photo in media.photos ?? const <rest_schema.WaypointPhoto>[])
      WaypointDetailsPhoto(url: photo.url.text, caption: photo.caption),
  ];
  final links = [
    for (final link in media.links ?? const <rest_schema.WaypointLink>[])
      WaypointDetailsLink(label: link.label, url: link.url.text),
  ];
  if (photos.isEmpty && links.isEmpty) return null;
  return WaypointDetailsMedia(
    photos: photos.isEmpty ? null : List.unmodifiable(photos),
    links: links.isEmpty ? null : List.unmodifiable(links),
  );
}

/// A waypoint's fields in the order they are shown, or `null` where it has
/// none.
List<WaypointDetailsProperty>? _propertiesOf(
  List<rest_schema.WaypointProperty>? properties,
) {
  if (properties == null || properties.isEmpty) return null;
  return List.unmodifiable([
    for (final property in properties)
      WaypointDetailsProperty(
        key: property.key,
        label: property.label,
        value: property.value,
        format: property.format,
      ),
  ]);
}
