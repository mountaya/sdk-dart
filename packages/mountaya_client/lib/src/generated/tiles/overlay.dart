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
import 'locales.dart';
import 'overlay_capabilities.dart';
import 'overlay_content_type.dart';
import 'tile_source.dart';

/// A built-in overlay layer drawn on top of a terrain base map, such as slope
/// steepness or snow depth. Carries everything needed to add it to a map: the
/// tile sources to register and which side of the wire handles each optional
/// capability.
final class Overlay {
  /// Creates an `Overlay` from the properties it is given.
  const Overlay({
    required this.capabilities,
    required this.content_type,
    required this.id,
    required this.locales,
    required this.slug,
    required this.sources,
  });

  /// Which of this overlay's options each side of the wire resolves, so read
  /// this before building the control. Where `server.timestamp` is true, a
  /// tile's `timestamp` selects the instant it depicts. Where it is false, the
  /// instant sent is ignored, and any change over time is the client's to draw
  /// from what it already holds. Two settings are refused. A `timestamp` that
  /// is not an RFC 3339 instant, or that lies more than three days before or
  /// six days after the request, is a `400` on every overlay tile, whether or
  /// not the overlay has a time dimension. Where `server.timestamp` is true, an
  /// instant more than 15 minutes from the current one is a `403` unless the
  /// organization's `with_overlays_control` safety rule allows it, a
  /// share-token request included.
  final OverlayCapabilities capabilities;

  /// What the overlay's tiles carry, which decides how they are drawn: a raster
  /// overlay is an image layer, a vector one is styled by the layers its
  /// specification declares. For a raster overlay it names the format of the
  /// tiles within its source's zoom range; a tile asked for deeper than that is
  /// cut from its ancestor and is always PNG, so read each tile's
  /// `Content-Type` header rather than this.
  final OverlayContentType content_type;

  /// Identifier of the overlay. `slug` is the value the Tile API takes; this is
  /// the one the catalog keys on.
  final core.String id;

  /// The overlay's display name and blurb per language. A language absent here
  /// is null rather than missing, which is the case to fall back from.
  final Locales locales;

  /// Stable, URL-safe identifier of the overlay, and the value the Tile API
  /// takes in `/v1/overlays/{overlay}/...`. Lowercase letters, digits and
  /// single hyphens, so it is safe in a path segment without escaping. The
  /// shape is declared here and on that path parameter identically, because a
  /// value this read hands a client is a value that client sends straight back.
  final core.String slug;

  /// Tile sources to register with the map renderer before this overlay can be
  /// drawn.
  final core.List<TileSource> sources;

  /// Reads an `Overlay` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Overlay fromJson(core.Object? json) {
    final map = wire.object(json);
    return Overlay(
      capabilities: wire.field(
        map,
        'capabilities',
        OverlayCapabilities.fromJson,
      ),
      content_type: wire.field(
        map,
        'content_type',
        OverlayContentType.fromJson,
      ),
      id: wire.field(map, 'id', wire.string),
      locales: wire.field(map, 'locales', Locales.fromJson),
      slug: wire.field(map, 'slug', wire.string),
      sources: wire.field(map, 'sources', wire.listOf(TileSource.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'capabilities': capabilities.toJson(),
    'content_type': content_type,
    'id': id,
    'locales': locales.toJson(),
    'slug': slug,
    'sources': [for (final e0 in sources) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Overlay &&
          other.capabilities == capabilities &&
          other.content_type == content_type &&
          other.id == id &&
          other.locales == locales &&
          other.slug == slug &&
          wire.same(other.sources, sources));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    capabilities,
    content_type,
    id,
    locales,
    slug,
    wire.hashOf(sources),
  ]);
}
