// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'category_overlays.dart';
import 'elevation.dart';
import 'overlay.dart';
import 'terrain.dart';

/// The built-in map layer catalog: the terrain base maps, the grouped overlay
/// layers, and the two layers that render itineraries and zones. `itineraries`
/// and `zones` are typed as overlays because that is what they are to a map:
/// one tile source each, registered the same way. But they are singular and
/// always present, so they sit beside the `overlays` groups rather than inside
/// them.
///
/// `elevation` is the one entry that draws nothing. It is the height raster the
/// terrains bake their relief from, and it is always present: the terrains and
/// the raster they are shaded from are published together, so a catalog that
/// offers a terrain offers the heights that terrain is drawn against.
final class Layers {
  /// Creates a `Layers` from the properties it is given.
  const Layers({
    required this.elevation,
    required this.itineraries,
    required this.overlays,
    required this.terrains,
    required this.zones,
  });

  /// The height raster a renderer turns into three-dimensional relief. Every
  /// catalog carries one, so a client registers the terrain source
  /// unconditionally rather than branching on whether heights are available.
  final Elevation elevation;

  /// The single layer that draws the itineraries this credential reaches, in
  /// the studio scope `organization_id` names when the catalog was asked for
  /// one, which its URL template then carries. It is typed as an overlay
  /// because that is what it is to a map, one tile source registered the same
  /// way, and it sits here rather than inside `overlays` because it is singular
  /// and always present: there is one of it, for every caller, and no group to
  /// file it under.
  final Overlay itineraries;

  /// The overlay catalog, grouped. Each group holds the overlays a caller can
  /// add to a map. Under a publishable key or a share token the overlays a map
  /// draws are the ones the organization's overlay allowlist admits, and the
  /// Tile API holds every overlay tile to it. The Tile API's own catalog,
  /// `getTileLayers`, lists only those, dropping a group left with none; the
  /// Map Studio API's `getLayers` lists every overlay whatever the allowlist
  /// says. From Mountaya's web application both list every overlay, in the
  /// person's own space and in each organization they are a member of, while
  /// the Tile API draws in the studio scope `organization_id` names: the points
  /// of interest alone in the person's own space and in an organization that
  /// does not hold Map Studio, and every overlay in one that does.
  final core.List<CategoryOverlays> overlays;

  /// The terrain base maps a caller can draw itineraries and zones on.
  final core.List<Terrain> terrains;

  /// The single layer that draws the zones this credential reaches, in the
  /// studio scope `organization_id` names when the catalog was asked for one,
  /// which its URL template then carries. Typed as an overlay and kept outside
  /// the `overlays` groups for the reason `itineraries` gives.
  final Overlay zones;

  /// Reads a `Layers` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Layers fromJson(core.Object? json) {
    final map = wire.object(json);
    return Layers(
      elevation: wire.field(map, 'elevation', Elevation.fromJson),
      itineraries: wire.field(map, 'itineraries', Overlay.fromJson),
      overlays: wire.field(
        map,
        'overlays',
        wire.listOf(CategoryOverlays.fromJson),
      ),
      terrains: wire.field(map, 'terrains', wire.listOf(Terrain.fromJson)),
      zones: wire.field(map, 'zones', Overlay.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'elevation': elevation.toJson(),
    'itineraries': itineraries.toJson(),
    'overlays': [for (final e0 in overlays) e0.toJson()],
    'terrains': [for (final e0 in terrains) e0.toJson()],
    'zones': zones.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Layers &&
          other.elevation == elevation &&
          other.itineraries == itineraries &&
          wire.same(other.overlays, overlays) &&
          wire.same(other.terrains, terrains) &&
          other.zones == zones);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    elevation,
    itineraries,
    wire.hashOf(overlays),
    wire.hashOf(terrains),
    zones,
  ]);
}
