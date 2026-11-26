import 'package:meta/meta.dart';

/// What picking a search result hands back, one kind per section, so one
/// handler answers every section: where to move the camera, what to frame and
/// what to open (`geo.search.rows`).
///
/// The kinds are `SearchPlacePayload`, `SearchPoiPayload`, `SearchWayPayload`,
/// `SearchItineraryPayload`, `SearchCollectionPayload` and `SearchZonePayload`.
///
/// A position is `[longitude, latitude]`, an altitude the wire's point carries
/// dropped, and a box `[west, south, east, north]`, each `null` where the
/// search answered none that names a place.
///
/// The family is the six kinds and no other, each in a file of its own; two
/// are equal where they are the same kind holding the same values, a list of
/// numbers compared as every list of the geo layer is.
@immutable
abstract base class SearchRowPayload {
  /// The constructor each kind of the family calls.
  const SearchRowPayload();
}
