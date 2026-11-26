import 'package:meta/meta.dart';

/// What an element handed an itinerary's id shows
/// (`geo.data.itinerary-resource`): nothing while it has no id,
/// `ItineraryResourceIdle`; nothing while its itinerary is read,
/// `ItineraryResourceResolving`; every projection at once once it is,
/// `ItineraryResourceResolved`; and nothing but why where it could not be
/// read, `ItineraryResourceFailed`.
///
/// No projection is ever shown without the others, and none of an itinerary
/// is shown while another is asked about. The family is the four states and
/// no other, each in a file of its own. Two idles are one state, two
/// resolvings one, and two resolved states one where they show the same
/// itinerary; a failure is equal to itself alone, since what a source threw
/// is no value to compare, so two failures are two states.
@immutable
abstract base class ItineraryResource {
  /// A state of an element.
  const ItineraryResource();
}
