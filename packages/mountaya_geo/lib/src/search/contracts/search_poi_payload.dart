import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'search_row_payload.dart';

/// What picking a point of interest hands back: its [point], where the camera
/// moves, and its [category], which picks the pin.
final class SearchPoiPayload extends SearchRowPayload {
  /// The point of interest of [category] at [point].
  const SearchPoiPayload({required this.point, this.category});

  /// The point of interest's point.
  final List<double> point;

  /// Its category, as the Data API spells it, or `null` where it states none.
  final data_schema.POICategory? category;

  @override
  bool operator ==(Object other) =>
      other is SearchPoiPayload &&
      geoEquals(other.point, point) &&
      other.category == category;

  @override
  int get hashCode => Object.hash('poi', geoHash(point), category);

  @override
  String toString() => 'SearchPoiPayload(point: $point, category: $category)';
}
