import 'itinerary_resource.dart';
import 'resolved_itinerary.dart';

/// An element showing its [itinerary], every projection at once.
final class ItineraryResourceResolved extends ItineraryResource {
  /// The state showing [itinerary].
  const ItineraryResourceResolved(this.itinerary);

  /// The itinerary shown, every projection of one answer.
  final ResolvedItinerary itinerary;

  @override
  bool operator ==(Object other) =>
      other is ItineraryResourceResolved && other.itinerary == itinerary;

  @override
  int get hashCode => itinerary.hashCode;

  @override
  String toString() => 'ItineraryResourceResolved($itinerary)';
}
