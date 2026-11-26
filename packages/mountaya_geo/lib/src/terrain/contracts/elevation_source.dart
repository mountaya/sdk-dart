import 'package:meta/meta.dart';

import 'elevation_encoding.dart';

/// The elevation tiles a terrain is read off (`geo.terrain.elevation-sample`):
/// the [encoding] its TileJSON names, the edge of a tile in pixels,
/// [tileSize], the catalogue's `elevation.tile_size`, and [zoom], the deepest
/// zoom the source serves, its TileJSON's `maxzoom`.
///
/// Two are equal where every member is.
@immutable
final class ElevationSource {
  /// The source of tiles [tileSize] pixels wide at [zoom], encoded by
  /// [encoding], `mapbox` where it names none.
  const ElevationSource({
    required this.tileSize,
    required this.zoom,
    this.encoding,
  });

  /// How a pixel stands for a height, or `null` where the TileJSON names no
  /// encoding, which reads as `mapbox`.
  final ElevationEncoding? encoding;

  /// The edge of a tile, in pixels.
  final int tileSize;

  /// The zoom the terrain is read at, the deepest the source serves.
  final int zoom;

  @override
  bool operator ==(Object other) =>
      other is ElevationSource &&
      other.encoding == encoding &&
      other.tileSize == tileSize &&
      other.zoom == zoom;

  @override
  int get hashCode => Object.hash(encoding, tileSize, zoom);

  @override
  String toString() =>
      'ElevationSource(encoding: $encoding, tileSize: $tileSize, '
      'zoom: $zoom)';
}
