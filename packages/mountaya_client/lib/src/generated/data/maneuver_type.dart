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

/// Maneuver type for a turn-by-turn direction step, derived from the routing
/// engine's instruction analysis. Clients template localized instruction text
/// from this type plus the step's name.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ManeuverType(core.String value) implements core.String {
  /// Turn left.
  static const ManeuverType turnLeft = ManeuverType('TURN_LEFT');

  /// Turn right.
  static const ManeuverType turnRight = ManeuverType('TURN_RIGHT');

  /// Sharp left.
  static const ManeuverType sharpLeft = ManeuverType('SHARP_LEFT');

  /// Sharp right.
  static const ManeuverType sharpRight = ManeuverType('SHARP_RIGHT');

  /// Slight left.
  static const ManeuverType slightLeft = ManeuverType('SLIGHT_LEFT');

  /// Slight right.
  static const ManeuverType slightRight = ManeuverType('SLIGHT_RIGHT');

  /// Continue straight.
  static const ManeuverType continue_ = ManeuverType('CONTINUE');

  /// Enter a roundabout.
  static const ManeuverType enterRoundabout = ManeuverType('ENTER_ROUNDABOUT');

  /// Exit a roundabout.
  static const ManeuverType exitRoundabout = ManeuverType('EXIT_ROUNDABOUT');

  /// Make a U-turn.
  static const ManeuverType uturn = ManeuverType('UTURN');

  /// Arrive at the destination.
  static const ManeuverType goal = ManeuverType('GOAL');

  /// Depart from the start.
  static const ManeuverType depart = ManeuverType('DEPART');

  /// Keep left.
  static const ManeuverType keepLeft = ManeuverType('KEEP_LEFT');

  /// Keep right.
  static const ManeuverType keepRight = ManeuverType('KEEP_RIGHT');

  /// Unknown or unclassified maneuver.
  static const ManeuverType unknown = ManeuverType('UNKNOWN');

  /// Reads a `ManeuverType` from its wire value, which may be one this build
  /// has never seen.
  static ManeuverType fromJson(core.Object? json) =>
      ManeuverType(wire.string(json));
}
