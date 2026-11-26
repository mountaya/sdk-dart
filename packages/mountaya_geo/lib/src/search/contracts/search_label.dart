import 'package:meta/meta.dart';

import 'search_label_kind.dart';

/// One word of a search result's title or second line, named by the wire
/// value it stands for, so a host's own words, or the localised names its
/// catalogue carries, word it (`geo.search.describe`).
///
/// [value] is the value as the wire spells it, an open vocabulary: a category
/// as the Data API spells it, `POPULATED_PLACE`, or a tag as OpenStreetMap
/// spells it, `alpine_hiking`. Two are equal where they name the same value of
/// the same kind.
@immutable
final class SearchLabel {
  /// The label of [value], a wire value of [kind].
  const SearchLabel({required this.kind, required this.value});

  /// What kind of value the label names.
  final SearchLabelKind kind;

  /// The value, as the wire spells it.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is SearchLabel && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'SearchLabel(${kind.name}, $value)';
}
