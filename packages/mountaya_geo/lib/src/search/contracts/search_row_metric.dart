import '../../geodesy/rules/geo_equals.dart';
import 'search_row_secondary.dart';

/// A second line that is an itinerary's figures, each `null` where the search
/// answered none, for the surface to state in its reader's units.
final class SearchRowMetric extends SearchRowSecondary {
  /// The figures [distance] and [ascent].
  const SearchRowMetric({this.distance, this.ascent});

  /// The itinerary's length, in meters.
  final double? distance;

  /// The itinerary's ascent, in meters.
  final int? ascent;

  @override
  bool operator ==(Object other) =>
      other is SearchRowMetric &&
      geoEquals(other.distance, distance) &&
      other.ascent == ascent;

  @override
  int get hashCode => Object.hash('metric', geoHash(distance), ascent);

  @override
  String toString() => 'SearchRowMetric(distance: $distance, ascent: $ascent)';
}
