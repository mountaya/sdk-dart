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

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;

/// A terrain rendition as a complete map style document, referenced by URL and
/// ready to hand to a map renderer unmodified. The URL is the Tile API's
/// `getTerrainStyle`, and every address the style holds is the Tile API's as
/// well, so a map draws the whole base map under the credential it sends there,
/// and no URL carries a credential of Mountaya's.
final class TerrainVariantAsStyle {
  /// Creates a `TerrainVariantAsStyle` from the properties it is given.
  const TerrainVariantAsStyle({required this.url});

  /// URL of the style document, ready to hand to a map renderer unmodified.
  /// Uncapped, unlike a URL a caller supplies: Mountaya issues this one, so
  /// there is no untrusted input for a ceiling to bound.
  final rfc3986.Url url;

  /// Reads a `TerrainVariantAsStyle` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static TerrainVariantAsStyle fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainVariantAsStyle(url: wire.field(map, 'url', wire.url));
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'url': url};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainVariantAsStyle && other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([url]);
}
