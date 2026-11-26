import '../../geodesy/rules/geo_equals.dart';
import 'search_row_payload.dart';

/// What picking a way hands back: its [anchor], where the camera moves, its
/// [bounds], framed, and its line, [coordinates], traced where the search
/// verified one.
final class SearchWayPayload extends SearchRowPayload {
  /// The way at [anchor], with its [bounds] and its [coordinates] where it
  /// states them.
  const SearchWayPayload({required this.anchor, this.bounds, this.coordinates});

  /// The way's anchor, its centroid.
  final List<double> anchor;

  /// The way's extent, or `null` where it states none.
  final List<double>? bounds;

  /// The way's line, as the wire traced it, or `null` where it states none.
  final List<List<double>>? coordinates;

  @override
  bool operator ==(Object other) =>
      other is SearchWayPayload &&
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
      'SearchWayPayload(anchor: $anchor, bounds: $bounds, '
      'coordinates: $coordinates)';
}
