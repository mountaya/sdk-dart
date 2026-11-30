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

/// Measurement unit a legend's values are expressed in. Determines the unit
/// suffix shown next to each legend step.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UnitLegend(core.String value) implements core.String {
  /// Speed in kilometers per hour (e.g. wind speed).
  static const UnitLegend kmh = UnitLegend('km/h');

  /// Angle in degrees (e.g. slope or aspect).
  static const UnitLegend degrees = UnitLegend('degrees');

  /// Length, depth or elevation in meters (e.g. snow depth).
  static const UnitLegend m = UnitLegend('m');

  /// Length or depth in centimeters (e.g. snowfall).
  static const UnitLegend cm = UnitLegend('cm');

  /// Temperature in degrees Celsius.
  static const UnitLegend celsius = UnitLegend('celsius');

  /// Ratio expressed as a percentage.
  static const UnitLegend percent = UnitLegend('percent');

  /// Reads a `UnitLegend` from its wire value, which may be one this build has
  /// never seen.
  static UnitLegend fromJson(core.Object? json) =>
      UnitLegend(wire.string(json));
}
