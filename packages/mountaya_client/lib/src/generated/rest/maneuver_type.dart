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

/// Turn-by-turn maneuver classification for one step of a routed segment: the
/// move a traveller makes where that step begins.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ManeuverType(core.String value) implements core.String {
  /// Turn left.
  static const ManeuverType turnLeft = ManeuverType('turn-left');

  /// Turn right.
  static const ManeuverType turnRight = ManeuverType('turn-right');

  /// Sharp left.
  static const ManeuverType sharpLeft = ManeuverType('sharp-left');

  /// Sharp right.
  static const ManeuverType sharpRight = ManeuverType('sharp-right');

  /// Slight left.
  static const ManeuverType slightLeft = ManeuverType('slight-left');

  /// Slight right.
  static const ManeuverType slightRight = ManeuverType('slight-right');

  /// Continue straight.
  static const ManeuverType continue_ = ManeuverType('continue');

  /// Enter a roundabout.
  static const ManeuverType enterRoundabout = ManeuverType('enter-roundabout');

  /// Exit a roundabout.
  static const ManeuverType exitRoundabout = ManeuverType('exit-roundabout');

  /// Make a U-turn.
  static const ManeuverType uturn = ManeuverType('uturn');

  /// Arrive at the destination.
  static const ManeuverType goal = ManeuverType('goal');

  /// Depart from the start.
  static const ManeuverType depart = ManeuverType('depart');

  /// Keep left.
  static const ManeuverType keepLeft = ManeuverType('keep-left');

  /// Keep right.
  static const ManeuverType keepRight = ManeuverType('keep-right');

  /// Unknown or unclassified maneuver.
  static const ManeuverType unknown = ManeuverType('unknown');

  /// Reads a `ManeuverType` from its wire value, which may be one this build
  /// has never seen.
  static ManeuverType fromJson(core.Object? json) =>
      ManeuverType(wire.string(json));
}
