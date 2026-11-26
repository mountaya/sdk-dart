import 'package:meta/meta.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show GeoJsonFeatureCollection, ZoomBounds;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import 'map_exception.dart';
import 'map_exception_kind.dart';
import 'map_source_kind.dart';

/// Where a map's layers read their data: the Tile API's tiles, a raster's,
/// an elevation raster's, or GeoJSON the app holds.
///
/// A tile source's [tiles] are the URL templates a renderer fetches for
/// itself, `{z}`, `{x}` and `{y}` in their places, as a tile specification
/// answers them: a template on the Tile API's origin is fetched with the
/// client's credential, and one on any other host with none. Two are equal
/// where they state the same.
@immutable
final class MapSource {
  /// A tiled source of [kind] serving [tiles] across [zoom], of [tileSize]
  /// pixels where it states one.
  MapSource.tiled({
    required this.id,
    required this.kind,
    required List<String> tiles,
    required ZoomBounds this.zoom,
    this.tileSize,
    this.attribution,
  }) : tiles = List.unmodifiable(tiles),
       data = null;

  /// A GeoJSON source of the features [data] holds.
  const MapSource.geoJson({
    required this.id,
    required GeoJsonFeatureCollection this.data,
    this.attribution,
  }) : kind = MapSourceKind.geoJson,
       tiles = const [],
       zoom = null,
       tileSize = null;

  /// The source a tile specification declares, its layers apart: a vector
  /// source, a raster's or an elevation raster's, of the size it states, the
  /// renderer's own where it states none, and only a raster's size stated
  /// (`map.specification.style`).
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.typeRefused], naming the
  /// type as the answer wrote it, for a type the contract does not declare,
  /// which a newer Tile API may add: read as one this build knows, its tiles
  /// would be fetched and decoded as what they are not.
  factory MapSource.fromTile(tile_schema.TileSource source) {
    final kind = switch (source.type) {
      tile_schema.TileSourceType.vector => MapSourceKind.vector,
      tile_schema.TileSourceType.raster => MapSourceKind.raster,
      tile_schema.TileSourceType.rasterDem => MapSourceKind.rasterDem,
      final other => throw MapException(
        MapExceptionKind.typeRefused,
        name: other.value,
      ),
    };
    return MapSource.tiled(
      id: source.id,
      kind: kind,
      tiles: source.tiles,
      zoom: ZoomBounds(
        minZoom: source.zoom_min.toDouble(),
        maxZoom: source.zoom_max.toDouble(),
      ),
      tileSize: kind == MapSourceKind.vector ? null : source.size?.value,
      attribution: source.attribution,
    );
  }

  /// The source's id, which a layer draws from it by.
  final String id;

  /// What the source serves, which MapLibre's style specification writes as its `type`.
  final MapSourceKind kind;

  /// The tiles' URL templates, none for a GeoJSON source.
  final List<String> tiles;

  /// The zoom levels the tiles are served at, `null` for a GeoJSON source.
  final ZoomBounds? zoom;

  /// The side of a raster tile, in pixels, or `null` for the renderer's own.
  final int? tileSize;

  /// The features a GeoJSON source holds, `null` for a tiled one.
  final GeoJsonFeatureCollection? data;

  /// The credit the source's data asks for, or `null` where it asks none.
  final String? attribution;

  /// This tiled source drawn from [tiles] in place of its own templates, every
  /// other member kept, as a map asks an overlay the server stamps for an
  /// instant (`map.overlays.instant`); a GeoJSON source, which reads no
  /// tiles, as it is.
  @internal
  MapSource withTiles(List<String> tiles) => switch (zoom) {
    final window? when data == null => MapSource.tiled(
      id: id,
      kind: kind,
      tiles: tiles,
      zoom: window,
      tileSize: tileSize,
      attribution: attribution,
    ),
    _ => this,
  };

  /// The source as MapLibre's style specification writes it: `{type, tiles,
  /// minzoom, maxzoom}` with `tileSize` where it states one, or `{type,
  /// data}`, and its `attribution` where it states one.
  @internal
  Map<String, Object?> toStyleJson() => {
    'type': kind.value,
    if (data case final features?) 'data': features.toJson(),
    if (data == null) 'tiles': tiles,
    if (zoom case final window?) ...{
      'minzoom': window.minZoom,
      'maxzoom': window.maxZoom,
    },
    'tileSize': ?tileSize,
    'attribution': ?attribution,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapSource &&
          other.id == id &&
          other.kind == kind &&
          geoEquals(other.tiles, tiles) &&
          other.zoom == zoom &&
          other.tileSize == tileSize &&
          other.data == data &&
          other.attribution == attribution;

  @override
  int get hashCode =>
      Object.hash(id, kind, geoHash(tiles), zoom, tileSize, data, attribution);

  @override
  String toString() =>
      'MapSource($id, ${kind.value}, tiles: $tiles, zoom: $zoom, tileSize: '
      '$tileSize, data: $data, attribution: $attribution)';
}
