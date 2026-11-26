import 'package:meta/meta.dart';

import 'layers_panel_mark.dart';

/// One entry a layers picker lists, a terrain or an overlay
/// (`geo.layers.picker-rows`): its slug, its name in the reader's language,
/// whether the selection holds it, and the mark it shows.
///
/// Two are equal where every member is.
@immutable
final class LayersPanelRow {
  /// The row of the entry [slug], named [label].
  const LayersPanelRow({
    required this.slug,
    required this.label,
    required this.isChecked,
    this.mark,
  });

  /// The entry's slug, which a press hands on.
  final String slug;

  /// The entry's name in the reader's language, else its English name, else
  /// its slug.
  final String label;

  /// Whether the selection holds the entry.
  final bool isChecked;

  /// What the row shows beside its label: its lock where the entry is out of
  /// the viewer's reach, a tick where the selection holds it, and nothing
  /// otherwise.
  final LayersPanelMark? mark;

  @override
  bool operator ==(Object other) =>
      other is LayersPanelRow &&
      other.slug == slug &&
      other.label == label &&
      other.isChecked == isChecked &&
      other.mark == mark;

  @override
  int get hashCode => Object.hash(slug, label, isChecked, mark);

  @override
  String toString() =>
      'LayersPanelRow(slug: $slug, label: $label, isChecked: $isChecked, '
      'mark: $mark)';
}
