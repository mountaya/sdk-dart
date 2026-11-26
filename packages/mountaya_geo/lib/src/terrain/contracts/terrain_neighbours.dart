import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The elevation of the ground one spacing to each side of a point, in
/// meters: north and south along its meridian, east and west along its
/// parallel (`geo.terrain.slope-aspect`).
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares.
@immutable
final class TerrainNeighbours {
  /// The elevations to the [north], [south], [east] and [west] of a point.
  const TerrainNeighbours({
    required this.north,
    required this.south,
    required this.east,
    required this.west,
  });

  /// The elevation one spacing to the north, in meters.
  final double north;

  /// The elevation one spacing to the south, in meters.
  final double south;

  /// The elevation one spacing to the east, in meters.
  final double east;

  /// The elevation one spacing to the west, in meters.
  final double west;

  @override
  bool operator ==(Object other) =>
      other is TerrainNeighbours &&
      geoEquals(other.north, north) &&
      geoEquals(other.south, south) &&
      geoEquals(other.east, east) &&
      geoEquals(other.west, west);

  @override
  int get hashCode =>
      Object.hash(geoHash(north), geoHash(south), geoHash(east), geoHash(west));

  @override
  String toString() =>
      'TerrainNeighbours(north: $north, south: $south, east: $east, '
      'west: $west)';
}
