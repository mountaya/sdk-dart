import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'search_highlight.dart';

/// A point of interest's own pin, in its category's glyph and colour, at
/// [point], the pin the tiles draw it with; one whose category the table
/// styles none of, or that states none, is marked as a place.
final class SearchPoiHighlight extends SearchHighlight {
  /// The pin of a point of interest of [category] at [point].
  const SearchPoiHighlight({required this.point, required this.category});

  /// Where the pin stands, `[longitude, latitude]`.
  final List<double> point;

  /// The point of interest's category, as the Data API spells it, or `null`
  /// where it states none.
  final data_schema.POICategory? category;

  @override
  bool operator ==(Object other) =>
      other is SearchPoiHighlight &&
      geoEquals(other.point, point) &&
      other.category == category;

  @override
  int get hashCode => Object.hash('poi', geoHash(point), category);

  @override
  String toString() => 'SearchPoiHighlight(point: $point, category: $category)';
}
