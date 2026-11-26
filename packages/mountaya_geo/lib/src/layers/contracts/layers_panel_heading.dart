import 'package:meta/meta.dart';

/// What heads a section of a layers picker (`geo.layers.picker-rows`): a word
/// of the elements' `layers` section, which `ElementsScope.word` reads in the
/// scope's language.
///
/// Every section is headed by a word: the terrains by `layers.terrain`, the
/// enrichments by `layers.enrichment`, the classic overlays by
/// `layers.overlays` and the time by `layers.time`. A classic category's own
/// name stands in the overlays' category switch (`LayersPanelCategory`), never
/// over a section.
///
/// ```dart
/// final title = scope.word(heading.word);
/// ```
///
/// Two are equal where they read the same word.
@immutable
final class LayersPanelHeading {
  /// A heading read as the word at [word], its section and its key joined by
  /// dots as `ElementsScope.word` reads one: `layers.terrain`.
  const LayersPanelHeading.word(this.word);

  /// The path of the word that heads the section.
  final String word;

  @override
  bool operator ==(Object other) =>
      other is LayersPanelHeading && other.word == word;

  @override
  int get hashCode => word.hashCode;

  @override
  String toString() => 'LayersPanelHeading.word($word)';
}
