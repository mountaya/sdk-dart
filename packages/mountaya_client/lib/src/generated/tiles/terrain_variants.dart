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
import 'terrain_variant_config.dart';

/// The light and dark renditions of a terrain. Both are always present, so a
/// client can follow the user's color scheme without refetching the catalog.
final class TerrainVariants {
  /// Creates a `TerrainVariants` from the properties it is given.
  const TerrainVariants({required this.dark, required this.light});

  /// The rendition to draw under a dark color scheme.
  final TerrainVariantConfig dark;

  /// The rendition to draw under a light color scheme.
  final TerrainVariantConfig light;

  /// Reads a `TerrainVariants` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainVariants fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainVariants(
      dark: wire.field(map, 'dark', TerrainVariantConfig.fromJson),
      light: wire.field(map, 'light', TerrainVariantConfig.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'dark': dark.toJson(),
    'light': light.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainVariants && other.dark == dark && other.light == light);

  @core.override
  core.int get hashCode => core.Object.hashAll([dark, light]);
}
