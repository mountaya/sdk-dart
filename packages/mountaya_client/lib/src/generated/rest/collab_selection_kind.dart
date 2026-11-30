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

/// The family of a selected collaboration entity: a segment or waypoint of the
/// itinerary. Unlike a lockable entity, a selection is never a zone.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabSelectionKind(core.String value)
    implements core.String {
  /// A segment of the itinerary.
  static const CollabSelectionKind segment = CollabSelectionKind('segment');

  /// A waypoint of the itinerary.
  static const CollabSelectionKind waypoint = CollabSelectionKind('waypoint');

  /// Reads a `CollabSelectionKind` from its wire value, which may be one this
  /// build has never seen.
  static CollabSelectionKind fromJson(core.Object? json) =>
      CollabSelectionKind(wire.string(json));
}
