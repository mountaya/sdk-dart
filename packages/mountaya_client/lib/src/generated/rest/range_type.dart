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

/// Unit family a range value is measured in. Shared vocabulary: it names the
/// measure an isochrone is computed against on the Data API, and the measure a
/// sourced zone's range values carry here, because a sourced zone is the
/// polygon an isochrone computed. One vocabulary gets one name on both
/// surfaces, spelled idiomatically on each: `time` here, `TIME` there.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const RangeType(core.String value) implements core.String {
  /// A budget of travel time, in seconds.
  static const RangeType time = RangeType('time');

  /// A budget of travel distance, in meters.
  static const RangeType distance = RangeType('distance');

  /// Reads a `RangeType` from its wire value, which may be one this build has
  /// never seen.
  static RangeType fromJson(core.Object? json) => RangeType(wire.string(json));
}
