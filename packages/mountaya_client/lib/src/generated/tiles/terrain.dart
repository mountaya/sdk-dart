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
import 'terrain_variants.dart';

/// A built-in terrain: the base map itineraries and zones are drawn on, such as
/// the summer topographic map or satellite imagery. `variants` carries its
/// light and dark renditions, `locales` its display name per language.
final class Terrain {
  /// Creates a `Terrain` from the properties it is given.
  const Terrain({
    required this.id,
    required this.locales,
    required this.slug,
    required this.variants,
  });

  /// Identifier of the terrain. `slug` is the value a person reads; this is the
  /// one the catalog keys on.
  final core.String id;

  /// The terrain's display name per language. Render from here rather than from
  /// `slug`: the slug is a stable identifier and is not translated.
  final Locales locales;

  /// Stable, URL-safe identifier of the terrain. Unlike the display name in
  /// `locales`, it does not change between languages or releases. Lowercase
  /// letters, digits and single hyphens, the same shape every slug on this
  /// surface carries.
  final core.String slug;

  /// The light and dark renditions of this terrain. Both are always present, so
  /// a client follows the user's color scheme without fetching the catalog
  /// again.
  final TerrainVariants variants;

  /// Reads a `Terrain` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Terrain fromJson(core.Object? json) {
    final map = wire.object(json);
    return Terrain(
      id: wire.field(map, 'id', wire.string),
      locales: wire.field(map, 'locales', Locales.fromJson),
      slug: wire.field(map, 'slug', wire.string),
      variants: wire.field(map, 'variants', TerrainVariants.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'locales': locales.toJson(),
    'slug': slug,
    'variants': variants.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Terrain &&
          other.id == id &&
          other.locales == locales &&
          other.slug == slug &&
          other.variants == variants);

  @core.override
  core.int get hashCode => core.Object.hashAll([id, locales, slug, variants]);
}
