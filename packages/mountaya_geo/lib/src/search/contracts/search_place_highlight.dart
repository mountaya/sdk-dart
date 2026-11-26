import '../../geodesy/rules/geo_equals.dart';
import 'search_highlight.dart';

/// The point-of-interest pin carrying a point, at [point]: how a place is
/// marked, and an itinerary's start and a zone's point, none of which has a
/// category of its own.
final class SearchPlaceHighlight extends SearchHighlight {
  /// The pin at [point].
  const SearchPlaceHighlight(this.point);

  /// Where the pin stands, `[longitude, latitude]`.
  final List<double> point;

  @override
  bool operator ==(Object other) =>
      other is SearchPlaceHighlight && geoEquals(other.point, point);

  @override
  int get hashCode => Object.hash('place', geoHash(point));

  @override
  String toString() => 'SearchPlaceHighlight(point: $point)';
}
