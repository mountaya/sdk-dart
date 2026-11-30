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

/// Slope steepness band, matching the steepness overlay's legend. Covers 25 to
/// 45+ degrees, the angle range where slopes become most hazardous.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SteepnessBand(core.String value) implements core.String {
  /// 25 to 30 degrees.
  static const SteepnessBand from25To30 = SteepnessBand('FROM_25_TO_30');

  /// 30 to 35 degrees.
  static const SteepnessBand from30To35 = SteepnessBand('FROM_30_TO_35');

  /// 35 to 40 degrees.
  static const SteepnessBand from35To40 = SteepnessBand('FROM_35_TO_40');

  /// 40 to 45 degrees.
  static const SteepnessBand from40To45 = SteepnessBand('FROM_40_TO_45');

  /// Above 45 degrees. Terrain rarely holds a deep snowpack at this angle but
  /// often presents other hazards such as cliffs.
  static const SteepnessBand above45 = SteepnessBand('ABOVE_45');

  /// Reads a `SteepnessBand` from its wire value, which may be one this build
  /// has never seen.
  static SteepnessBand fromJson(core.Object? json) =>
      SteepnessBand(wire.string(json));
}
