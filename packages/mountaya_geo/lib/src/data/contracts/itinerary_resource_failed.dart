import 'itinerary_resource.dart';

/// An element whose itinerary could not be read, showing nothing, with what
/// its source failed with.
///
/// A failure is equal to itself alone, since what a source threw is no value
/// to compare.
final class ItineraryResourceFailed extends ItineraryResource {
  /// The state of a read that failed with [cause].
  const ItineraryResourceFailed(this.cause);

  /// What the source failed with.
  final Object cause;

  @override
  String toString() => 'ItineraryResourceFailed($cause)';
}
