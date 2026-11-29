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

/// MIME type of overlay tile content.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const OverlayContentType(core.String value)
    implements core.String {
  /// Raster PNG tile.
  static const OverlayContentType png = OverlayContentType('image/png');

  /// Vector Mapbox Vector Tile (MVT) in Protocol Buffer format.
  static const OverlayContentType protobuf = OverlayContentType(
    'application/x-protobuf',
  );

  /// Raster WebP tile.
  static const OverlayContentType webp = OverlayContentType('image/webp');

  /// Reads an `OverlayContentType` from its wire value, which may be one this
  /// build has never seen.
  static OverlayContentType fromJson(core.Object? json) =>
      OverlayContentType(wire.string(json));
}
