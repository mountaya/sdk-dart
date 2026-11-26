import 'package:meta/meta.dart';

/// The second line under a search result's title (`geo.search.rows`): a
/// sentence worded for the reader, a `SearchRowText`; an itinerary's distance
/// and ascent for the surface to state in its reader's units, a
/// `SearchRowMetric`; or a collection's count of itineraries for the surface to
/// pluralise in its language, a `SearchRowCount`.
///
/// The family is the three kinds and no other, each in a file of its own; two
/// are equal where they are the same kind holding the same values, each number
/// the same number.
@immutable
abstract base class SearchRowSecondary {
  /// A second line.
  const SearchRowSecondary();
}
