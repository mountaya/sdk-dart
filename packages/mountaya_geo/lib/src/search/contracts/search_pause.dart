import 'package:meta/meta.dart';

import '../engines/search_engine.dart';

/// How long a query goes unchanged before a search asks a round for it
/// (`geo.search.typing-pause`): a length of time from zero up, zero asking a
/// round as the query is typed.
///
/// It is built by [of], which is the refusal: a pause below zero is no
/// `SearchPause`, since it is a search set up wrong rather than a wish to ask
/// at once, so a search is never built with one, as a cap outside the range is
/// no `SearchLimit`. [standard] is the pause a search takes where it is given
/// none, `searchTypingPause`. Two are equal where they hold one length.
@immutable
final class SearchPause {
  const SearchPause._(this.duration);

  /// Answers the pause [duration], or `null` where it lies below zero.
  static SearchPause? of(Duration duration) =>
      duration.isNegative ? null : SearchPause._(duration);

  /// The pause a search takes where it is given none: `searchTypingPause`,
  /// 150 ms.
  static const SearchPause standard = SearchPause._(searchTypingPause);

  /// How long the query goes unchanged, from zero up.
  final Duration duration;

  @override
  bool operator ==(Object other) =>
      other is SearchPause && other.duration == duration;

  @override
  int get hashCode => duration.hashCode;

  @override
  String toString() => 'SearchPause($duration)';
}
