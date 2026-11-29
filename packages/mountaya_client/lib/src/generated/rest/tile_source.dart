// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'tile_layer.dart';
import 'tile_source_size.dart';
import 'tile_source_type.dart';

/// A single map source to register with `map.addSource()`. Bundles the
/// `{z}/{x}/{y}` tile URL template, the source kind, its zoom bounds, and the
/// render-layers that draw from it.
final class TileSource {
  /// Creates a `TileSource` from the properties it is given.
  const TileSource({
    this.attribution,
    required this.id,
    required this.layers,
    this.size,
    required this.tiles,
    required this.type,
    required this.zoom_max,
    required this.zoom_min,
  });

  /// Attribution HTML to display on the map for this source: the credit of
  /// whoever supplies its data, Mountaya for a resource source and the data
  /// provider for an overlay. Pass through to the `attribution` option of
  /// `map.addSource()`.
  final core.String? attribution;

  /// Unique source identifier. Use it as the first argument to
  /// `map.addSource()` and as the `source` of every layer that draws from it.
  ///
  /// Declared as a string rather than a UUID so that it stays opaque: a
  /// resource source is named by the resource's id, and an overlay or aggregate
  /// source by a fixed identifier of its own. Every one of them is spelled as a
  /// UUID, but that shape is not part of this contract, so treat it as an
  /// opaque string and match it against a layer's `source` rather than parsing
  /// it.
  final core.String id;

  /// Render-layers to draw from this source, in paint order. Each becomes one
  /// `map.addLayer()` call.
  final core.List<TileLayer> layers;

  /// Edge length in pixels of one raster tile, for `map.addSource()`'s
  /// `tileSize`. Omitted for vector sources, which have no pixel size of their
  /// own.
  final TileSourceSize? size;

  /// Tile URL templates with `{z}`, `{x}`, and `{y}` placeholders that the map
  /// library expands per tile. Usually a single entry pointing at the matching
  /// `{z}/{x}/{y}` endpoint. Hand the template to the map library with its
  /// placeholders intact: the library substitutes them as it pans and zooms, so
  /// a template expanded before it is handed over produces one tile rather than
  /// a map. An overlay's template, and in a layer catalog the itinerary and
  /// zone layers' templates, carry the `organization_id` the specification or
  /// the catalog was asked for with, when one was sent, as a query string of
  /// its own, so a credential added to such a template joins it with `&` rather
  /// than starting a second `?`.
  final core.List<core.String> tiles;

  /// What kind of data the source serves, which decides how a map library reads
  /// its tiles. A `raster-dem` source carries elevation rather than pixels, so
  /// it feeds terrain and hillshade rather than being drawn directly.
  final TileSourceType type;

  /// Deepest zoom a map library requests this source's tiles at. A layer drawn
  /// from the source can reach deeper, and a map overzooms the source's tiles
  /// for it. It says where to ask rather than what is refused: a tile asked for
  /// deeper is still served, and on a specification served to a publishable key
  /// the value is brought within the organization's zoom bounds.
  final core.int zoom_max;

  /// Shallowest zoom a map library requests this source's tiles at. Like
  /// `zoom_max`, it says where to ask rather than what is refused, and on a
  /// specification served to a publishable key it is brought within the
  /// organization's zoom bounds.
  final core.int zoom_min;

  /// Reads a `TileSource` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static TileSource fromJson(core.Object? json) {
    final map = wire.object(json);
    return TileSource(
      attribution: wire.fieldOrNull(map, 'attribution', wire.string),
      id: wire.field(map, 'id', wire.string),
      layers: wire.field(map, 'layers', wire.listOf(TileLayer.fromJson)),
      size: wire.fieldOrNull(map, 'size', TileSourceSize.fromJson),
      tiles: wire.field(map, 'tiles', wire.listOf(wire.string)),
      type: wire.field(map, 'type', TileSourceType.fromJson),
      zoom_max: wire.field(map, 'zoom_max', wire.integer),
      zoom_min: wire.field(map, 'zoom_min', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'attribution': ?attribution,
    'id': id,
    'layers': [for (final e0 in layers) e0.toJson()],
    'size': ?size,
    'tiles': tiles,
    'type': type,
    'zoom_max': zoom_max,
    'zoom_min': zoom_min,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TileSource &&
          other.attribution == attribution &&
          other.id == id &&
          wire.same(other.layers, layers) &&
          other.size == size &&
          wire.same(other.tiles, tiles) &&
          other.type == type &&
          other.zoom_max == zoom_max &&
          other.zoom_min == zoom_min);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    attribution,
    id,
    wire.hashOf(layers),
    size,
    wire.hashOf(tiles),
    type,
    zoom_max,
    zoom_min,
  ]);
}
