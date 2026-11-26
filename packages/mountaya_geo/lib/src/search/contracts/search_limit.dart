import 'package:meta/meta.dart';

import '../rules/is_search_limit.dart';

/// The cap a search round asks each branch for: a whole number from 1 to
/// `searchLimitMax`, the range the Data API takes (`geo.search.query`).
///
/// It is built by [of], which is the refusal: a cap outside the range is no
/// `SearchLimit`, so a search never asks a round the API would refuse once per
/// branch, as an error line in every section, for a round that did nothing
/// wrong. A search given none asks the API's own default. Two are equal where
/// they hold one cap.
@immutable
final class SearchLimit {
  const SearchLimit._(this.value);

  /// Answers the cap [value], or `null` where it lies outside 1 to
  /// `searchLimitMax` (`isSearchLimit`).
  static SearchLimit? of(int value) =>
      isSearchLimit(value) ? SearchLimit._(value) : null;

  /// The cap, from 1 to `searchLimitMax`.
  final int value;

  @override
  bool operator ==(Object other) =>
      other is SearchLimit && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'SearchLimit($value)';
}
