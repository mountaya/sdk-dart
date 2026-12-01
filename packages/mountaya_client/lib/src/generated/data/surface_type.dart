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

/// Classification of the ground surface a stretch of route is carried on: what
/// it is paved with, rather than the character of the way.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SurfaceType(core.String value) implements core.String {
  /// Unknown or unclassified surface.
  static const SurfaceType unknown = SurfaceType('UNKNOWN');

  /// Generic paved surface.
  static const SurfaceType paved = SurfaceType('PAVED');

  /// Generic unpaved surface.
  static const SurfaceType unpaved = SurfaceType('UNPAVED');

  /// Asphalt surface.
  static const SurfaceType asphalt = SurfaceType('ASPHALT');

  /// Concrete surface.
  static const SurfaceType concrete = SurfaceType('CONCRETE');

  /// Cobblestone surface.
  static const SurfaceType cobblestone = SurfaceType('COBBLESTONE');

  /// Metal surface.
  static const SurfaceType metal = SurfaceType('METAL');

  /// Wooden surface.
  static const SurfaceType wood = SurfaceType('WOOD');

  /// Compacted gravel surface.
  static const SurfaceType compactedGravel = SurfaceType('COMPACTED_GRAVEL');

  /// Fine gravel surface.
  static const SurfaceType fineGravel = SurfaceType('FINE_GRAVEL');

  /// Gravel surface.
  static const SurfaceType gravel = SurfaceType('GRAVEL');

  /// Dirt surface.
  static const SurfaceType dirt = SurfaceType('DIRT');

  /// Natural ground surface.
  static const SurfaceType ground = SurfaceType('GROUND');

  /// Ice surface.
  static const SurfaceType ice = SurfaceType('ICE');

  /// Paving stones surface.
  static const SurfaceType pavingStones = SurfaceType('PAVING_STONES');

  /// Sand surface.
  static const SurfaceType sand = SurfaceType('SAND');

  /// Woodchips surface.
  static const SurfaceType woodchips = SurfaceType('WOODCHIPS');

  /// Grass surface.
  static const SurfaceType grass = SurfaceType('GRASS');

  /// Grass paver surface.
  static const SurfaceType grassPaver = SurfaceType('GRASS_PAVER');

  /// Reads a `SurfaceType` from its wire value, which may be one this build has
  /// never seen.
  static SurfaceType fromJson(core.Object? json) =>
      SurfaceType(wire.string(json));
}
