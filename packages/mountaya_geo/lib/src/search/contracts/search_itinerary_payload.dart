import '../../geodesy/rules/geo_equals.dart';
import 'search_row_payload.dart';

/// What picking an itinerary hands back: its id, which opens it, framed on its
/// [bounds] and started at its [start] where the search answered them.
///
/// An itinerary is addressed by its id, so a missing extent costs the framing
/// and nothing else.
final class SearchItineraryPayload extends SearchRowPayload {
  /// The itinerary [itineraryId], with its [bounds] and its [start] where it
  /// states them.
  const SearchItineraryPayload({
    required this.itineraryId,
    this.bounds,
    this.start,
  });

  /// The id the picked itinerary is opened by, as the Map Studio API names it.
  final String itineraryId;

  /// Its extent, or `null` where it states none.
  final List<double>? bounds;

  /// Its start, or `null` where it states none.
  final List<double>? start;

  @override
  bool operator ==(Object other) =>
      other is SearchItineraryPayload &&
      other.itineraryId == itineraryId &&
      geoEquals(other.bounds, bounds) &&
      geoEquals(other.start, start);

  @override
  int get hashCode =>
      Object.hash('itinerary', itineraryId, geoHash(bounds), geoHash(start));

  @override
  String toString() =>
      'SearchItineraryPayload(itineraryId: $itineraryId, bounds: $bounds, start: $start)';
}
