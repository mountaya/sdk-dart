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

/// Classification of the kind of way a stretch of route follows: the character
/// of the path itself, rather than what it is paved with.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WayType(core.String value) implements core.String {
  /// Unknown or unclassified way type.
  static const WayType unknown = WayType('UNKNOWN');

  /// State road or highway.
  static const WayType stateRoad = WayType('STATE_ROAD');

  /// Standard road.
  static const WayType road = WayType('ROAD');

  /// Urban street.
  static const WayType street = WayType('STREET');

  /// Walking or hiking path.
  static const WayType path = WayType('PATH');

  /// Unpaved track.
  static const WayType track = WayType('TRACK');

  /// Designated cycleway.
  static const WayType cycleway = WayType('CYCLEWAY');

  /// Pedestrian footway.
  static const WayType footway = WayType('FOOTWAY');

  /// Stairs or steps.
  static const WayType steps = WayType('STEPS');

  /// Ferry crossing.
  static const WayType ferry = WayType('FERRY');

  /// Road under construction.
  static const WayType construction = WayType('CONSTRUCTION');

  /// Reads a `WayType` from its wire value, which may be one this build has
  /// never seen.
  static WayType fromJson(core.Object? json) => WayType(wire.string(json));
}
