import 'package:meta/meta.dart';

/// What a result list's status line announces (`geo.search.list-state`), named
/// by the [key] of the word it reads in the `search` section of the elements'
/// words: that a branch failed, that nothing was found, or how many rows the
/// list shows.
///
/// Two are equal where they read one word and announce one count.
@immutable
final class SearchListStatus {
  const SearchListStatus._(this.key, this.count);

  /// Announces how many rows the list shows, [count], `search.resultCount`, a
  /// counted word (`geo.i18n.counted-words`).
  const SearchListStatus.resultCount(int count) : this._('resultCount', count);

  /// The status announcing that a branch under the filter failed,
  /// `search.error`.
  static const SearchListStatus error = SearchListStatus._('error', null);

  /// The status announcing that nothing was found, `search.emptyTitle`.
  static const SearchListStatus emptyTitle = SearchListStatus._(
    'emptyTitle',
    null,
  );

  /// The key of the word the status reads in the `search` section: `error`,
  /// `emptyTitle` or `resultCount`.
  final String key;

  /// How many rows the list shows, where the status counts them, and `null`
  /// otherwise.
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is SearchListStatus && other.key == key && other.count == count;

  @override
  int get hashCode => Object.hash(key, count);

  @override
  String toString() => count == null
      ? 'SearchListStatus($key)'
      : 'SearchListStatus($key, $count)';
}
