import 'package:meta/meta.dart';

/// One tile of an elevation source on the Web Mercator grid
/// (`geo.terrain.elevation-sample`): its zoom [z], its column [x] from the
/// antimeridian eastwards and its row [y] from the north.
///
/// It is the tile `getElevationTile` is asked for, and the key its pixels are
/// handed under to `terrainFromElevationTiles`. Two are equal where every
/// member is.
@immutable
final class ElevationTile {
  /// The tile at column [x] and row [y] of zoom [z].
  const ElevationTile({required this.z, required this.x, required this.y});

  /// The tile's zoom.
  final int z;

  /// The tile's column, from 0 at the antimeridian eastwards.
  final int x;

  /// The tile's row, from 0 at the north edge of the world southwards.
  final int y;

  @override
  bool operator ==(Object other) =>
      other is ElevationTile && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);

  @override
  String toString() => 'ElevationTile(z: $z, x: $x, y: $y)';
}
