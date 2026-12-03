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

/// OpenStreetMap primitive type identifying how a feature is represented in the
/// OSM data model.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const OSMType(core.String value) implements core.String {
  /// OSM node (a single point with coordinates).
  static const OSMType node = OSMType('NODE');

  /// OSM way (an ordered list of nodes forming a line or polygon).
  static const OSMType way = OSMType('WAY');

  /// OSM relation (a grouping of nodes, ways, or other relations).
  static const OSMType relation = OSMType('RELATION');

  /// Reads an `OSMType` from its wire value, which may be one this build has
  /// never seen.
  static OSMType fromJson(core.Object? json) => OSMType(wire.string(json));
}
