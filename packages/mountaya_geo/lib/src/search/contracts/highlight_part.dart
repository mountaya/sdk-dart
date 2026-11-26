import 'package:meta/meta.dart';

/// One run of a title as a search result draws it: [text], as the title
/// writes it, and whether the query matched it (`geo.search.highlight`).
///
/// The parts of a title, joined in order, are the title. Two are equal where
/// they hold the same text and the same flag.
@immutable
final class HighlightPart {
  /// A run of [text], matched where [match] says so.
  const HighlightPart({required this.text, required this.match});

  /// The run, as the title spells it.
  final String text;

  /// Whether the run is part of what the query matched.
  final bool match;

  @override
  bool operator ==(Object other) =>
      other is HighlightPart && other.text == text && other.match == match;

  @override
  int get hashCode => Object.hash(text, match);

  @override
  String toString() => 'HighlightPart(text: "$text", match: $match)';
}
