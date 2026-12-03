// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'tile_layer_type.dart';
import 'tile_legend.dart';

/// A single render-layer to add with `map.addLayer()`. Carries the style type,
/// paint and layout objects, the source it draws from, the vector
/// `source_layer` to pull, the zoom bounds, and an optional legend.
final class TileLayer {
  /// Creates a `TileLayer` from the properties it is given.
  const TileLayer({
    this.filter,
    required this.id,
    required this.key,
    required this.layout,
    this.legend,
    required this.paint,
    this.source,
    required this.source_layer,
    required this.type,
    required this.zoom_max,
    required this.zoom_min,
  });

  /// Optional MapLibre/Mapbox filter expression restricting which features the
  /// layer renders. Pass through to the `filter` option of `map.addLayer()`.
  /// Omitted when no filter applies; never null and never an empty array.
  final core.List<core.Object?>? filter;

  /// Unique layer identifier. Use it as the first argument to `map.addLayer()`.
  ///
  /// A composite path rather than a UUID, for example
  /// `itineraries/<itinerary_id>/lines`. Treat it as an opaque string: the
  /// shape is a rendering detail and is free to change, and it is the only kind
  /// of `id` on this surface that a UUID parser would reject.
  final core.String id;

  /// Stable, human-readable concept slug grouping render-layers that depict the
  /// same map concept (e.g. "parking", "hillshade"). Unlike `id`, which is the
  /// per-layer unique identifier, `key` MAY repeat across several layers of the
  /// same overlay when one concept is rendered with multiple layers (a fill
  /// plus a symbol, for instance). Clients group and toggle layers by `key`;
  /// `id` remains the uniqueness guarantee.
  ///
  /// The empty string is a real value, and means this layer belongs to no named
  /// concept: an itinerary's own line layers carry it. Group by `key` only
  /// after discarding the empty ones, or every unnamed layer collapses into one
  /// group.
  final core.String key;

  /// MapLibre/Mapbox layout properties for this layer (e.g. `visibility`,
  /// symbol placement). Pass through to the `layout` option of
  /// `map.addLayer()`. Null when the layer needs no layout overrides.
  final core.Map<core.String, core.Object?>? layout;

  /// Optional legend describing how to read the layer's colors or scale. Drives
  /// the map UI legend; not consumed by `map.addLayer()`. Omitted when the
  /// layer has no legend; never null.
  final TileLegend? legend;

  /// MapLibre/Mapbox paint properties for this layer (colors, opacity, widths,
  /// data-driven expressions). Pass through to the `paint` option of
  /// `map.addLayer()`. Null when the layer relies on style defaults.
  final core.Map<core.String, core.Object?>? paint;

  /// Identifier of the source this layer draws from. Matches the `id` of the
  /// enclosing tile source.
  final core.String? source;

  /// Name of the layer within a vector tile to render (e.g. "fills", "points",
  /// "lines"). Pass through to the `source-layer` option of `map.addLayer()`.
  /// Only meaningful for vector sources.
  final core.String source_layer;

  /// How this layer draws, and what `paint` may carry: a map library maps it
  /// onto its own layer type, so pass it through rather than inferring one from
  /// the source.
  final TileLayerType type;

  /// Highest zoom level at which the layer is drawn. Pass to the `maxzoom`
  /// option of `map.addLayer()`.
  final core.int zoom_max;

  /// Lowest zoom level at which the layer is drawn. Pass to the `minzoom`
  /// option of `map.addLayer()`.
  final core.int zoom_min;

  /// Reads a `TileLayer` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static TileLayer fromJson(core.Object? json) {
    final map = wire.object(json);
    return TileLayer(
      filter: wire.fieldOrNull(map, 'filter', wire.listOf(wire.any)),
      id: wire.field(map, 'id', wire.string),
      key: wire.field(map, 'key', wire.string),
      layout: wire.fieldOrNull(map, 'layout', wire.mapOf(wire.any)),
      legend: wire.fieldOrNull(map, 'legend', TileLegend.fromJson),
      paint: wire.fieldOrNull(map, 'paint', wire.mapOf(wire.any)),
      source: wire.fieldOrNull(map, 'source', wire.string),
      source_layer: wire.field(map, 'source_layer', wire.string),
      type: wire.field(map, 'type', TileLayerType.fromJson),
      zoom_max: wire.field(map, 'zoom_max', wire.integer),
      zoom_min: wire.field(map, 'zoom_min', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'filter': ?filter,
    'id': id,
    'key': key,
    'layout': layout,
    'legend': ?legend?.toJson(),
    'paint': paint,
    'source': ?source,
    'source_layer': source_layer,
    'type': type,
    'zoom_max': zoom_max,
    'zoom_min': zoom_min,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TileLayer &&
          wire.same(other.filter, filter) &&
          other.id == id &&
          other.key == key &&
          wire.same(other.layout, layout) &&
          other.legend == legend &&
          wire.same(other.paint, paint) &&
          other.source == source &&
          other.source_layer == source_layer &&
          other.type == type &&
          other.zoom_max == zoom_max &&
          other.zoom_min == zoom_min);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(filter),
    id,
    key,
    wire.hashOf(layout),
    legend,
    wire.hashOf(paint),
    source,
    source_layer,
    type,
    zoom_max,
    zoom_min,
  ]);
}
