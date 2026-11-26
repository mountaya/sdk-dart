import 'itinerary_resource.dart';

/// An element with no itinerary to show, which asks nothing.
final class ItineraryResourceIdle extends ItineraryResource {
  /// The idle state.
  const ItineraryResourceIdle();

  @override
  bool operator ==(Object other) => other is ItineraryResourceIdle;

  @override
  int get hashCode => (ItineraryResourceIdle).hashCode;

  @override
  String toString() => 'ItineraryResourceIdle()';
}
