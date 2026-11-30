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

/// MapLibre/Mapbox layer style type determining how features are drawn.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const TileLayerType(core.String value) implements core.String {
  /// Draw the source's tiles as a raster image.
  static const TileLayerType raster = TileLayerType('raster');

  /// Shade the terrain from an elevation-encoded raster-dem source.
  static const TileLayerType hillshade = TileLayerType('hillshade');

  /// Fill the interior of polygon features.
  static const TileLayerType fill = TileLayerType('fill');

  /// Stroke line features, and the outlines of polygons.
  static const TileLayerType line = TileLayerType('line');

  /// Draw a circle at each point feature.
  static const TileLayerType circle = TileLayerType('circle');

  /// Draw an icon and/or text label at each feature.
  static const TileLayerType symbol = TileLayerType('symbol');

  /// Reads a `TileLayerType` from its wire value, which may be one this build
  /// has never seen.
  static TileLayerType fromJson(core.Object? json) =>
      TileLayerType(wire.string(json));
}
