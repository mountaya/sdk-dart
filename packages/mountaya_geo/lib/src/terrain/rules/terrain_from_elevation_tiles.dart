import 'dart:math' as math;
import 'dart:typed_data';

import '../contracts/elevation_encoding.dart';
import '../contracts/elevation_source.dart';
import '../contracts/elevation_tile.dart';
import '../contracts/terrain_neighbours.dart';
import '../contracts/terrain_reading.dart';
import 'decode_elevation.dart';
import 'slope_aspect_from_neighbours.dart';

/// How far from a point, in degrees, its four neighbours are read: one
/// ten-thousandth of a degree to its north, south, east and west
/// (`geo.terrain.elevation-sample`).
const double elevationNeighbourDegrees = 0.0001;

/// The bytes each pixel of a tile handed to [terrainFromElevationTiles] takes:
/// red, green, blue and alpha.
const int _bytesPerPixel = 4;

/// The terrain at [position], `[longitude, latitude]`, read off the elevation
/// tiles of [source] at hand, [tiles], each its pixels by its place on the
/// grid (`geo.terrain.elevation-sample`).
///
/// A tile's pixels are its RGBA bytes, row by row from the north and each row
/// from the west, four bytes a pixel and `source.tileSize` pixels a side, as
/// a platform's image codec writes a decoded image: the alpha channel is read
/// by no encoding. The terrain is read at five places, the point and
/// [elevationNeighbourDegrees] to its north, south, east and west, each placed
/// on the grid at the source's zoom by Web Mercator and its height the
/// bilinear mix of the four pixel centres around it, each row mixed from its
/// western pixel to its eastern, then the northern row and the southern, so
/// pixels that agree give their own height exactly. A pixel's column is taken
/// by whole turns of the world, so the antimeridian is crossed. The slope and
/// the aspect are `slopeAspectFromNeighbours` over the four neighbours at the
/// point's latitude.
///
/// `null` where a tile a place needs is not at hand, or holds too few bytes,
/// where a place is past Web Mercator's latitude or no finite number, and
/// where the source's encoding reads no height.
TerrainReading? terrainFromElevationTiles(
  List<double> position,
  ElevationSource source,
  Map<ElevationTile, Uint8List> tiles,
) {
  final places = elevationSamplePlaces(position);
  if (places == null) return null;
  final encoding = source.encoding ?? ElevationEncoding.mapbox;
  final heights = <double>[];
  for (final (longitude, latitude) in places) {
    final pixels = elevationPixelsAt(longitude, latitude, source);
    if (pixels == null) return null;
    double? height(int column, int row) {
      final tile = ElevationTile(
        z: source.zoom,
        x: column ~/ source.tileSize,
        y: row ~/ source.tileSize,
      );
      final bytes = tiles[tile];
      if (bytes == null) return null;
      final at =
          ((row % source.tileSize) * source.tileSize +
              column % source.tileSize) *
          _bytesPerPixel;
      if (at + 2 >= bytes.length) return null;
      return decodeElevationChannels(
        bytes[at],
        bytes[at + 1],
        bytes[at + 2],
        encoding,
      );
    }

    final northWest = height(pixels.west, pixels.north);
    final northEast = height(pixels.east, pixels.north);
    final southWest = height(pixels.west, pixels.south);
    final southEast = height(pixels.east, pixels.south);
    if (northWest == null ||
        northEast == null ||
        southWest == null ||
        southEast == null) {
      return null;
    }
    final northern = northWest + (northEast - northWest) * pixels.across;
    final southern = southWest + (southEast - southWest) * pixels.across;
    heights.add(northern + (southern - northern) * pixels.down);
  }
  final sloped = slopeAspectFromNeighbours(
    TerrainNeighbours(
      north: heights[1],
      south: heights[2],
      east: heights[3],
      west: heights[4],
    ),
    position[1],
    elevationNeighbourDegrees,
  );
  return TerrainReading(
    elevation: heights[0],
    slope: sloped.slope,
    aspect: sloped.aspect,
  );
}

/// The five places the terrain at [position] is read at, each
/// `(longitude, latitude)`: the point, then its neighbours to the north, the
/// south, the east and the west; `null` where [position] holds no longitude
/// and latitude.
List<(double, double)>? elevationSamplePlaces(List<double> position) {
  if (position.length < 2) return null;
  final longitude = position[0];
  final latitude = position[1];
  return [
    (longitude, latitude),
    (longitude, latitude + elevationNeighbourDegrees),
    (longitude, latitude - elevationNeighbourDegrees),
    (longitude + elevationNeighbourDegrees, latitude),
    (longitude - elevationNeighbourDegrees, latitude),
  ];
}

/// The four pixel centres around [longitude], [latitude] on [source]'s grid,
/// their columns [west] and [east], wrapped by whole turns, and rows [north]
/// and [south], each counted on the whole world's grid, with how far the place
/// lies [across] from the western column and [down] from the northern row;
/// `null` where the place is no finite number or a row is past the world's
/// top or bottom edge.
({int west, int east, int north, int south, double across, double down})?
elevationPixelsAt(double longitude, double latitude, ElevationSource source) {
  if (source.tileSize <= 0 || source.zoom < 0) return null;
  final world = source.tileSize * math.pow(2, source.zoom).toInt();
  final radians = latitude * (math.pi / 180);
  final x = (longitude + 180) / 360 * world;
  final y =
      (1 - math.log(math.tan(math.pi / 4 + radians / 2)) / math.pi) / 2 * world;
  if (!x.isFinite || !y.isFinite) return null;
  // A pixel's centre stands half a pixel past its corner.
  final u = x - 0.5;
  final v = y - 0.5;
  final column = u.floor();
  final row = v.floor();
  if (row < 0 || row + 1 >= world) return null;
  return (
    west: column % world,
    east: (column + 1) % world,
    north: row,
    south: row + 1,
    across: u - column,
    down: v - row,
  );
}
