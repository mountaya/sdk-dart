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

/// Compass octant of a downhill aspect direction.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AspectOctant(core.String value) implements core.String {
  /// North-facing (337.5-22.5 degrees).
  static const AspectOctant north = AspectOctant('NORTH');

  /// Northeast-facing (22.5-67.5 degrees).
  static const AspectOctant northEast = AspectOctant('NORTH_EAST');

  /// East-facing (67.5-112.5 degrees).
  static const AspectOctant east = AspectOctant('EAST');

  /// Southeast-facing (112.5-157.5 degrees).
  static const AspectOctant southEast = AspectOctant('SOUTH_EAST');

  /// South-facing (157.5-202.5 degrees).
  static const AspectOctant south = AspectOctant('SOUTH');

  /// Southwest-facing (202.5-247.5 degrees).
  static const AspectOctant southWest = AspectOctant('SOUTH_WEST');

  /// West-facing (247.5-292.5 degrees).
  static const AspectOctant west = AspectOctant('WEST');

  /// Northwest-facing (292.5-337.5 degrees).
  static const AspectOctant northWest = AspectOctant('NORTH_WEST');

  /// Reads an `AspectOctant` from its wire value, which may be one this build
  /// has never seen.
  static AspectOctant fromJson(core.Object? json) =>
      AspectOctant(wire.string(json));
}
