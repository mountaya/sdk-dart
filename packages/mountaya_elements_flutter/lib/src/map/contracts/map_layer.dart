import 'package:meta/meta.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart' show ZoomBounds, tileLayerRank;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// One layer a map draws above its base map: the source it draws from, how
/// it draws, the concept it draws, and the rank it draws at.
///
/// It is a layer as MapLibre's style specification writes one: [type], the
/// [paint] and [layout] properties under their style names (`line-color`,
/// `visibility`), a [filter] expression and the [zoom] window it draws
/// across, each JSON value a `Map`, a `List`, a `String`, a `num`, a `bool` or
/// `null`. A layer of a greater [rank] draws above one of a lesser, two of one
/// rank in the order they were added, the later above, and every one above
/// the base map's own layers, which take no rank: the bands are `LayerRank`'s,
/// and a tile specification's layers take the rank their source layer
/// declares.
///
/// Two are equal where they state the same, each JSON value compared
/// structurally.
@immutable
final class MapLayer {
  /// A layer stating the members given.
  MapLayer({
    required this.id,
    required this.type,
    required this.source,
    required this.rank,
    this.sourceLayer,
    this.key,
    Map<String, Object?> paint = const {},
    Map<String, Object?> layout = const {},
    this.filter,
    this.zoom,
  }) : paint = Map.unmodifiable(paint),
       layout = Map.unmodifiable(layout);

  /// The layer a tile specification declares, drawing from the source it
  /// names or, where it names none, from [source], the source it is listed
  /// under, at the rank its source layer declares in [ranks], the contract's
  /// table unless a consumer patches it (`map.specification.style`).
  ///
  /// A `null` paint or layout is none. A raster or a hillshade layer reads a
  /// raster source, so it carries no source layer and no filter, both of which
  /// name what lies inside a vector tile; an empty source layer is the wire's
  /// way of saying there is none, and its empty key the same of a concept.
  factory MapLayer.fromTile(
    tile_schema.TileLayer layer, {
    required String source,
    Map<String, int>? ranks,
  }) {
    final raster = _readsRaster(layer.type);
    return MapLayer(
      id: layer.id,
      type: layer.type,
      source: layer.source ?? source,
      sourceLayer: raster || layer.source_layer.isEmpty
          ? null
          : layer.source_layer,
      key: layer.key.isEmpty ? null : layer.key,
      rank: tileLayerRank(layer, ranks: ranks),
      paint: layer.paint ?? const {},
      layout: layer.layout ?? const {},
      filter: raster ? null : layer.filter,
      zoom: ZoomBounds(
        minZoom: layer.zoom_min.toDouble(),
        maxZoom: layer.zoom_max.toDouble(),
      ),
    );
  }

  /// The layer's id on the map, which replaces the layer added under it
  /// before.
  final String id;

  /// How the layer draws: a line, a fill, a circle, a symbol, a raster or a
  /// hillshade.
  final tile_schema.TileLayerType type;

  /// The id of the source the layer draws from.
  final String source;

  /// The layer of a vector source's tiles it draws, or `null` for a source
  /// with none.
  final String? sourceLayer;

  /// The concept the layer draws, as the layers catalogue names it
  /// (`parking`, `hillshade`), which several layers of one overlay may share,
  /// or `null` for a layer that draws no named concept (`map.layers.keys`).
  final String? key;

  /// The band the layer draws at, `LayerRank`'s number for one of its bands,
  /// or one between two.
  final int rank;

  /// The layer's paint properties, by their style names.
  final Map<String, Object?> paint;

  /// The layer's layout properties, by their style names.
  final Map<String, Object?> layout;

  /// The expression a feature is drawn under, or `null` for every feature.
  final Object? filter;

  /// The zoom window the layer draws across, or `null` for every zoom.
  final ZoomBounds? zoom;

  /// Whether the layer's layout hides it, `visibility` written `none`.
  bool get isHidden => layout['visibility'] == 'none';

  /// Returns this layer with [paint] and [layout] in place of its own,
  /// everything else as it is.
  @internal
  MapLayer withProperties({
    Map<String, Object?>? paint,
    Map<String, Object?>? layout,
  }) => MapLayer(
    id: id,
    type: type,
    source: source,
    rank: rank,
    sourceLayer: sourceLayer,
    key: key,
    paint: paint ?? this.paint,
    layout: layout ?? this.layout,
    filter: filter,
    zoom: zoom,
  );

  /// Returns this layer with its layout's `visibility` written [visibility],
  /// `visible` or `none`, everything else as it is.
  @internal
  MapLayer withVisibility(String visibility) =>
      withProperties(layout: {...layout, 'visibility': visibility});

  /// The layer as MapLibre's style specification writes it, `{id, type,
  /// source, source-layer, filter, layout, paint, minzoom, maxzoom}`, each
  /// member it does not state left out, an empty paint and an empty layout
  /// among them.
  @internal
  Map<String, Object?> toStyleJson() => {
    'id': id,
    'type': type.value,
    'source': source,
    'source-layer': ?sourceLayer,
    'filter': ?filter,
    if (layout.isNotEmpty) 'layout': layout,
    if (paint.isNotEmpty) 'paint': paint,
    if (zoom case final window?) ...{
      'minzoom': window.minZoom,
      'maxzoom': window.maxZoom,
    },
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapLayer &&
          other.id == id &&
          other.type == type &&
          other.source == source &&
          other.sourceLayer == sourceLayer &&
          other.key == key &&
          other.rank == rank &&
          geoEquals(other.paint, paint) &&
          geoEquals(other.layout, layout) &&
          geoEquals(other.filter, filter) &&
          other.zoom == zoom;

  @override
  int get hashCode => Object.hash(
    id,
    type,
    source,
    sourceLayer,
    key,
    rank,
    geoHash(paint),
    geoHash(layout),
    geoHash(filter),
    zoom,
  );

  @override
  String toString() =>
      'MapLayer($id, ${type.value}, source: $source, sourceLayer: '
      '$sourceLayer, key: $key, rank: $rank, paint: $paint, layout: $layout, '
      'filter: $filter, zoom: $zoom)';
}

/// Whether a layer of [type] reads a raster source, which holds no source
/// layer and no feature to filter.
bool _readsRaster(tile_schema.TileLayerType type) =>
    type == tile_schema.TileLayerType.raster ||
    type == tile_schema.TileLayerType.hillshade;
