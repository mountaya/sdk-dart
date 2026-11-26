import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// How an itinerary is read by its id, and the seam that keeps Geo from
/// calling the network: the app's own call, `getItinerary` through its
/// client, wired in one line, answering the itinerary with its segments, its
/// groups and its waypoints in one round trip, or failing with what an
/// element shows as its failure (`geo.data.itinerary-resource`).
///
/// [surface] is the surface the itinerary is read from: `null` for the one
/// the credential reads by default, the draft for a member of its
/// organization, and `ReadSurface.published` for the published
/// snapshot. A source is handed to an `ItineraryResourceCache`, one per
/// client, which shares its answer with every engine handed that cache.
///
/// ```dart
/// final ItinerarySource source = (id, surface) async => (await mountaya
///         .studio.itineraries
///         .getItinerary(
///           itinerary_id: id,
///           query: rest_schema.GetItineraryQuery(surface: surface),
///         ))
///     .data;
/// ```
typedef ItinerarySource =
    Future<rest_schema.ItineraryWithDetails> Function(
      String itineraryId,
      rest_schema.ReadSurface? surface,
    );
