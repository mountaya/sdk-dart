import 'package:meta/meta.dart';

/// How a map's camera moves onto a picked search result (`geo.search.pick`):
/// a `SearchPickFit` frames an extent, and a `SearchPickFly` flies to a point
/// at a zoom.
///
/// The family is the two moves and no other, each in a file of its own; two
/// are equal where they are of one kind holding the same numbers, `NaN` the
/// same as `NaN` and 0 another than -0.
@immutable
abstract base class SearchPickCamera {
  /// A camera move.
  const SearchPickCamera();
}
