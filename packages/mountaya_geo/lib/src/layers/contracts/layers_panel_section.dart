import 'package:meta/meta.dart';

import 'layers_panel_category.dart';
import 'layers_panel_choice.dart';
import 'layers_panel_heading.dart';
import 'layers_panel_row.dart';

/// One section of a layers picker (`geo.layers.picker-rows`): what heads it,
/// the choice its rows make, the catalogue category it lists, the classic
/// categories the overlays' switch names, and its rows, in the catalogue's
/// order.
///
/// Two are equal where every member is, the categories and the rows compared
/// in order.
@immutable
final class LayersPanelSection {
  /// A section headed by [heading] whose [rows] make [choice], listing
  /// [category] and switching between [categories], each of which it holds as
  /// given.
  LayersPanelSection({
    required this.heading,
    required this.choice,
    required List<LayersPanelRow> rows,
    this.category,
    List<LayersPanelCategory> categories = const [],
  }) : rows = List.unmodifiable(rows),
       categories = List.unmodifiable(categories);

  /// What heads the section.
  final LayersPanelHeading heading;

  /// The choice the section's rows make.
  final LayersPanelChoice choice;

  /// The slug of the catalogue category the section lists: the enrichment
  /// category's for the enrichments, the category the overlays open on for
  /// the overlays, and `null` for the terrains and the time.
  final String? category;

  /// Each classic category holding an overlay, in the catalogue's order, for
  /// the overlays, of which the picker shows one at a time behind a switch
  /// where it lists two or more; none for every other section.
  final List<LayersPanelCategory> categories;

  /// The section's entries, in the catalogue's order: the open category's
  /// overlays for the overlays, and none for the time.
  final List<LayersPanelRow> rows;

  @override
  bool operator ==(Object other) {
    if (other is! LayersPanelSection ||
        other.heading != heading ||
        other.choice != choice ||
        other.category != category ||
        other.categories.length != categories.length ||
        other.rows.length != rows.length) {
      return false;
    }
    for (var index = 0; index < categories.length; index++) {
      if (other.categories[index] != categories[index]) return false;
    }
    for (var index = 0; index < rows.length; index++) {
      if (other.rows[index] != rows[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    heading,
    choice,
    category,
    Object.hashAll(categories),
    Object.hashAll(rows),
  );

  @override
  String toString() =>
      'LayersPanelSection(heading: $heading, choice: $choice, '
      'category: $category, categories: $categories, rows: $rows)';
}
