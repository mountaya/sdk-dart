import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// Whether [waypoint] has no fact for a card to state
/// (`geo.profile.waypoint-summary`): no service, no timing, no contact, no
/// photo, no link and no custom field.
///
/// Its description is no part of it, since a card states the facts under a
/// header that already carries the description.
bool waypointDeclaresNothing(rest_schema.ItineraryWaypoint waypoint) =>
    waypoint.amenities.isEmpty &&
    waypoint.timing == null &&
    waypoint.contact == null &&
    (waypoint.media?.photos?.isEmpty ?? true) &&
    (waypoint.media?.links?.isEmpty ?? true) &&
    (waypoint.properties?.isEmpty ?? true);
