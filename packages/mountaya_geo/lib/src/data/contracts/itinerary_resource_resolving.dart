import 'itinerary_resource.dart';

/// An element whose itinerary is being read, showing nothing until it lands.
final class ItineraryResourceResolving extends ItineraryResource {
  /// The resolving state.
  const ItineraryResourceResolving();

  @override
  bool operator ==(Object other) => other is ItineraryResourceResolving;

  @override
  int get hashCode => (ItineraryResourceResolving).hashCode;

  @override
  String toString() => 'ItineraryResourceResolving()';
}
