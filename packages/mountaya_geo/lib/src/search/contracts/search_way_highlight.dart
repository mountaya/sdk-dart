import '../../geodesy/rules/geo_equals.dart';
import 'search_highlight.dart';

/// A way's line, [coordinates], with a dot at each of its two ends where it
/// traces two positions or more, else its extent, [bounds], washed and
/// outlined dashed, else a pin at its [anchor].
final class SearchWayHighlight extends SearchHighlight {
  /// The way at [anchor], with its [bounds] and its line, [coordinates], where
  /// it states them.
  const SearchWayHighlight({
    required this.anchor,
    this.bounds,
    this.coordinates,
  });

  /// The way's anchor, where its pin stands when it draws neither a line nor
  /// an extent.
  final List<double> anchor;

  /// The way's extent, `[west, south, east, north]`, or `null` where it states
  /// none.
  final List<double>? bounds;

  /// The way's line as the search traced it, or `null` where it states none.
  final List<List<double>>? coordinates;

  @override
  bool operator ==(Object other) =>
      other is SearchWayHighlight &&
      geoEquals(other.anchor, anchor) &&
      geoEquals(other.bounds, bounds) &&
      geoEquals(other.coordinates, coordinates);

  @override
  int get hashCode => Object.hash(
    'way',
    geoHash(anchor),
    geoHash(bounds),
    geoHash(coordinates),
  );

  @override
  String toString() =>
      'SearchWayHighlight(anchor: $anchor, bounds: $bounds, '
      'coordinates: $coordinates)';
}
