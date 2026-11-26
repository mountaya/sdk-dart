part of 'readout_row.dart';

/// The point of interest a readout states at the detail zoom: its [name], its
/// Data API [category] where the table names one, and its [label], the
/// reader's word for the category.
final class ReadoutPoiRow extends ReadoutRow {
  /// The row given.
  const ReadoutPoiRow({
    required this.name,
    required this.category,
    required this.label,
  });

  /// The point's name, or `null` where it has none.
  final String? name;

  /// The Data API category its tile's category reads as
  /// (`geo.layers.poi-category`), or `null` where the table names none.
  final data_schema.POICategory? category;

  /// The category as the reader reads it: the host's word for it, else its
  /// English title, and the tile's own category titled where the table names
  /// none.
  final String label;

  @override
  String get row => 'poi';

  @override
  bool operator ==(Object other) =>
      other is ReadoutPoiRow &&
      other.name == name &&
      other.category == category &&
      other.label == label;

  @override
  int get hashCode => Object.hash(name, category, label);

  @override
  String toString() =>
      'ReadoutPoiRow(name: $name, category: $category, label: $label)';
}
