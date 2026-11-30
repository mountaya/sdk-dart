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

/// Unit family a range value is measured in. Shared vocabulary with the Map
/// Studio API, which carries the same two members as `RangeType` for a sourced
/// zone's range values, because a sourced zone is the polygon an isochrone
/// computed. Each surface spells it idiomatically: `TIME` here, `time` there.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const RangeType(core.String value) implements core.String {
  /// A budget of travel time, in seconds.
  static const RangeType time = RangeType('TIME');

  /// A budget of travel distance, in meters.
  static const RangeType distance = RangeType('DISTANCE');

  /// Reads a `RangeType` from its wire value, which may be one this build has
  /// never seen.
  static RangeType fromJson(core.Object? json) => RangeType(wire.string(json));
}
