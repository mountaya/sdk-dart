import 'package:mountaya_geo/mountaya_geo.dart' show RoadAccessKind;

/// The opening of the id of the image a kind's stripe pattern is drawn as:
/// `road-access-stripe-` then the kind, which the stripe layer names and the
/// renderer draws.
const String roadAccessStripeImagePrefix = 'road-access-stripe-';

/// Returns the id of the image a restricted stretch of [kind] is striped
/// with, `road-access-stripe-` then the kind's id, as the stripe layer beside
/// an itinerary's line names it.
String roadAccessStripeImageId(RoadAccessKind kind) =>
    '$roadAccessStripeImagePrefix${kind.id}';

/// Returns the kind of restricted stretch whose stripe pattern the image id
/// [id] names, or `null` for an id that names none.
///
/// An id names one where it is `road-access-stripe-` followed by a kind's id,
/// as the stripe layer beside an itinerary's line names it
/// (`roadAccessLayersOf`), the whole id read exactly. An id under the prefix
/// whose tail is no kind is left missing, so no stretch is ever striped in a
/// colour no kind has, and any other id is left to the map's other answers.
RoadAccessKind? readRoadAccessStripeImageId(String id) {
  if (!id.startsWith(roadAccessStripeImagePrefix)) return null;
  final tail = id.substring(roadAccessStripeImagePrefix.length);
  return RoadAccessKind.values.where((kind) => kind.id == tail).firstOrNull;
}
