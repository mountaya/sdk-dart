import '../contracts/elevation_source.dart';
import '../contracts/elevation_tile.dart';
import 'terrain_from_elevation_tiles.dart';

/// The tiles of [source] the terrain at [position], `[longitude, latitude]`,
/// is read off (`geo.terrain.elevation-sample`), ordered by column then row:
/// those holding the four pixel centres around each of the five places
/// `terrainFromElevationTiles` reads, the point and its neighbours
/// `elevationNeighbourDegrees` away, at the source's zoom.
///
/// A point near a tile's edge needs the tile beside it too, and one at the
/// antimeridian the tile across it. A place past Web Mercator's latitude, or
/// no finite number, needs no tile, so a point past it reads none.
List<ElevationTile> elevationTilesAt(
  List<double> position,
  ElevationSource source,
) {
  final places = elevationSamplePlaces(position);
  if (places == null) return const [];
  final needed = <ElevationTile>{};
  for (final (longitude, latitude) in places) {
    final pixels = elevationPixelsAt(longitude, latitude, source);
    if (pixels == null) continue;
    for (final column in [pixels.west, pixels.east]) {
      for (final row in [pixels.north, pixels.south]) {
        needed.add(
          ElevationTile(
            z: source.zoom,
            x: column ~/ source.tileSize,
            y: row ~/ source.tileSize,
          ),
        );
      }
    }
  }
  return needed.toList()..sort((a, b) {
    final byColumn = a.x.compareTo(b.x);
    return byColumn != 0 ? byColumn : a.y.compareTo(b.y);
  });
}
