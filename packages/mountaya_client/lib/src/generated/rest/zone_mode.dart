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

/// How a zone's area was drawn or computed. Every mode stores a single Polygon;
/// the mode records the tool that produced it, so a client can reopen the zone
/// in the same editor. A zone computed from a `source` is always `polygon`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ZoneMode(core.String value) implements core.String {
  /// Drawn vertex by vertex, or computed from a `source`.
  static const ZoneMode polygon = ZoneMode('polygon');

  /// A circle around a center, stored as the polygon that traces it.
  static const ZoneMode circle = ZoneMode('circle');

  /// A sensor's coverage band between two radii, stored as the polygon that
  /// traces it.
  static const ZoneMode sensor = ZoneMode('sensor');

  /// A pie slice swept from a center, stored as the polygon that traces it.
  static const ZoneMode sector = ZoneMode('sector');

  /// Drawn freehand.
  static const ZoneMode freehand = ZoneMode('freehand');

  /// Reads a `ZoneMode` from its wire value, which may be one this build has
  /// never seen.
  static ZoneMode fromJson(core.Object? json) => ZoneMode(wire.string(json));
}
