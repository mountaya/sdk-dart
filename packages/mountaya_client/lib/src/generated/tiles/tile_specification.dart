// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'tile_source.dart';

/// Rendering specification for a tile resource. Returned by every
/// `/specification` endpoint and consumed once while a map is initializing:
/// iterate `sources` and call `map.addSource()` for each, then iterate the
/// `layers` inside each source and call `map.addLayer()` for each. The map
/// library then fetches the `{z}/{x}/{y}` tiles automatically. A collection's
/// specification also carries `bbox`, the extent of the itineraries its tiles
/// draw, which is where to fit the camera once the sources are registered.
///
/// Served to a publishable key, every `zoom_min` and `zoom_max` in it is
/// already narrowed to the organization's zoom-bounds safety rule, so a map
/// that follows it asks only for tiles that rule serves. A layer's range is
/// intersected with the bounds, and a layer whose range lies wholly outside
/// them is left out, as is a source left with no layer. A source's own range is
/// clamped into the bounds rather than intersected, so a source whose tiles
/// stop below the bounds still reports a range inside them, and the tiles past
/// its own ceiling are cut from their ancestors.
final class TileSpecification {
  /// Creates a `TileSpecification` from the properties it is given.
  const TileSpecification({this.bbox, required this.sources});

  /// The extent of the itineraries this specification's tiles draw, as [west,
  /// south, east, north] in WGS 84 decimal degrees. This is the flat four-tuple
  /// every bounding box on every Mountaya surface uses. Exactly four numbers,
  /// longitude first in each pair, every longitude between -180 and 180.
  ///
  /// Of the two boxes the longitudes allow, read as written and read across the
  /// antimeridian, it is the narrower, the one as written when they are as
  /// wide. One across the antimeridian has west greater than east, as RFC 7946
  /// section 5.2 writes such a box: itineraries near 179.8 and -179.9 degrees
  /// answer `[179.8, s, -179.9, n]`, a box 0.3 degrees wide, rather than the
  /// 359.7 degrees the same longitudes span as written. Any other box this
  /// answers has west at or below east, the minimum corner first. A map library
  /// that takes a box only with west below east, MapLibre's `fitBounds()` among
  /// them, is handed east plus 360 for one that crosses: `[179.8, s, 180.1,
  /// n]`.
  ///
  /// Fit the map's camera to it once the sources are registered, with
  /// MapLibre's `fitBounds()` for instance, so the map opens on every itinerary
  /// the tiles draw rather than on the `center` and `zoom` it was created with.
  /// When it is null there is nothing to fit to, and the map keeps its own
  /// camera.
  ///
  /// Carried by a collection's specification and by no other: every other
  /// specification leaves it out. On a collection's it is always present. It
  /// spans every line and point of the collection's itineraries that its tiles
  /// draw for the same credential, the same `surface` and the same resolved
  /// `with_itineraries`, each as it is drawn: under a publishable key alone,
  /// and under a key with a session token minted without `user_id`, the public
  /// ones of the key's organization, as last published; under a key with a
  /// session token naming a member, every one the key's organization owns, as
  /// its draft, or as last published when `surface=published` asks for the
  /// published snapshots; under a collection share token, every one the
  /// collection holds, as last published. Zones never count toward it, drawn or
  /// not. It is not clipped to the organization's geographic boundaries, so
  /// under a publishable key it can reach past them, where a tile is refused.
  ///
  /// Null when none of those itineraries is drawn: the collection holds none
  /// this credential is served, none it is served has a geometry yet, or
  /// `with_itineraries` resolves to off, which on a publishable-key request
  /// includes the organization's safety rule keeping collection itineraries
  /// off. Under a key, another organization's collection draws none, so its box
  /// is null.
  final core.List<core.double>? bbox;

  /// Map sources to register, in order. Each becomes one `map.addSource()` call
  /// and carries the render-layers to draw from it.
  final core.List<TileSource> sources;

  /// Reads a `TileSpecification` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TileSpecification fromJson(core.Object? json) {
    final map = wire.object(json);
    return TileSpecification(
      bbox: wire.fieldOrNull(map, 'bbox', wire.listOf(wire.number)),
      sources: wire.field(map, 'sources', wire.listOf(TileSource.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'bbox': ?bbox,
    'sources': [for (final e0 in sources) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TileSpecification &&
          wire.same(other.bbox, bbox) &&
          wire.same(other.sources, sources));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(bbox), wire.hashOf(sources)]);
}
