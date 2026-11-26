import 'package:meta/meta.dart';

/// What a map draws for the result a reader picked from a search, so the
/// answer stays on the map while the list is read
/// (`map.search.result-highlight`), as picking the result marks it
/// (`geo.search.pick`): a `SearchPlaceHighlight`, a `SearchPoiHighlight` or a
/// `SearchWayHighlight`.
///
/// A position is `[longitude, latitude]` and a box `[west, south, east,
/// north]`, as a search row's payload holds them, a box across the
/// antimeridian written with its west edge east of its east one. One is drawn
/// at a time, above everything else on the map, in the map's accent.
///
/// The family is the three kinds and no other, each in a file of its own; two
/// are equal where they are of one kind holding the same values, a list of
/// numbers compared as every list of the geo layer is, `NaN` the same as `NaN`
/// and 0 another than -0.
@immutable
abstract base class SearchHighlight {
  /// The constructor each kind of the family calls.
  const SearchHighlight();
}
