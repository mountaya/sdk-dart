import '../contracts/search_collection_payload.dart';
import '../contracts/search_highlight.dart';
import '../contracts/search_itinerary_payload.dart';
import '../contracts/search_pick.dart';
import '../contracts/search_pick_fit.dart';
import '../contracts/search_pick_fly.dart';
import '../contracts/search_place_highlight.dart';
import '../contracts/search_place_payload.dart';
import '../contracts/search_poi_highlight.dart';
import '../contracts/search_poi_payload.dart';
import '../contracts/search_row_payload.dart';
import '../contracts/search_way_highlight.dart';
import '../contracts/search_way_payload.dart';
import '../contracts/search_zone_payload.dart';

/// The zoom a camera flies to on a picked result that states a point and no
/// extent, close enough to read the place it lands on (`geo.search.pick`).
const double pointZoom = 13;

/// What picking a search result does to a map (`geo.search.pick`): it frames
/// the result's extent where it states one and otherwise flies to its point at
/// [pointZoom], then marks it with the map's search highlight
/// (`map.search.result-highlight`).
///
/// A place, a point of interest and a way are marked as themselves, a way with
/// its extent and its line where it states them; an itinerary is marked at its
/// start and a zone at its point, each as a place is. A result with neither an
/// extent nor a point, which a collection always is, a set of itineraries with
/// no place of its own, moves nothing and marks nothing. An extent is framed as
/// the result writes it, across the antimeridian where its west edge lies east
/// of its east one.
///
/// The mark is what the map's search highlight is handed, so a surface that
/// marks every pick hands it even where it is `null`, which takes the mark of
/// the pick before down.
SearchPick pickTarget(SearchRowPayload payload) => switch (payload) {
  SearchPlacePayload(:final point, :final bounds) => _pick(
    bounds,
    point,
    SearchPlaceHighlight(point),
  ),
  SearchPoiPayload(:final point, :final category) => _pick(
    null,
    point,
    SearchPoiHighlight(point: point, category: category),
  ),
  SearchWayPayload(:final anchor, :final bounds, :final coordinates) => _pick(
    bounds,
    anchor,
    SearchWayHighlight(
      anchor: anchor,
      bounds: bounds,
      coordinates: coordinates,
    ),
  ),
  SearchItineraryPayload(:final bounds, :final start) => _pick(
    bounds,
    start,
    start == null ? null : SearchPlaceHighlight(start),
  ),
  SearchZonePayload(:final bounds, :final point) => _pick(
    bounds,
    point,
    point == null ? null : SearchPlaceHighlight(point),
  ),
  SearchCollectionPayload() => const SearchPick(),
  _ => const SearchPick(),
};

/// Frames [bounds] where there are some, else flies to [point] where there is
/// one, else stays, and marks [mark].
SearchPick _pick(
  List<double>? bounds,
  List<double>? point,
  SearchHighlight? mark,
) {
  if (bounds != null) {
    return SearchPick(camera: SearchPickFit(bounds), mark: mark);
  }
  if (point != null) {
    return SearchPick(
      camera: SearchPickFly(center: point, zoom: pointZoom),
      mark: mark,
    );
  }
  return SearchPick(mark: mark);
}
