import 'search_row_secondary.dart';

/// A second line that is a sentence: a category, a figure, the place's region
/// and country (`geo.search.describe`).
final class SearchRowText extends SearchRowSecondary {
  /// The line reading [text].
  const SearchRowText(this.text);

  /// The sentence.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is SearchRowText && other.text == text;

  @override
  int get hashCode => Object.hash('text', text);

  @override
  String toString() => 'SearchRowText($text)';
}
