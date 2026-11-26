import '../../geodesy/rules/geo_equals.dart';
import 'search_row_payload.dart';

/// What picking a geocoded place hands back: its [point], where the camera
/// moves, and its [bounds], framed where it has some.
final class SearchPlacePayload extends SearchRowPayload {
  /// The place at [point], with its extent, [bounds], where it states one.
  const SearchPlacePayload({required this.point, this.bounds});

  /// The place's point.
  final List<double> point;

  /// The place's extent, or `null` where it states none.
  final List<double>? bounds;

  @override
  bool operator ==(Object other) =>
      other is SearchPlacePayload &&
      geoEquals(other.point, point) &&
      geoEquals(other.bounds, bounds);

  @override
  int get hashCode => Object.hash('place', geoHash(point), geoHash(bounds));

  @override
  String toString() => 'SearchPlacePayload(point: $point, bounds: $bounds)';
}
