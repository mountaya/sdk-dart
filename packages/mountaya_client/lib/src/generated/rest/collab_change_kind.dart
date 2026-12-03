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

/// The resource family a collaboration change frame reports on. It restates the
/// family already named by the frame's event type, so a consumer that routes on
/// the decoded payload alone never has to split the type string to learn it.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabChangeKind(core.String value)
    implements core.String {
  /// An itinerary.
  static const CollabChangeKind itinerary = CollabChangeKind('itinerary');

  /// A segment of an itinerary.
  static const CollabChangeKind segment = CollabChangeKind('segment');

  /// A waypoint of an itinerary.
  static const CollabChangeKind waypoint = CollabChangeKind('waypoint');

  /// A zone.
  static const CollabChangeKind zone = CollabChangeKind('zone');

  /// A collection.
  static const CollabChangeKind collection = CollabChangeKind('collection');

  /// Reads a `CollabChangeKind` from its wire value, which may be one this
  /// build has never seen.
  static CollabChangeKind fromJson(core.Object? json) =>
      CollabChangeKind(wire.string(json));
}
