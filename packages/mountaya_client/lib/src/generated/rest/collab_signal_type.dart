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

/// Discriminator for the kind of collaboration signal a client sends into an
/// itinerary's real-time session over POST
/// /v1/itineraries/{itinerary_id}/collab.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabSignalType(core.String value)
    implements core.String {
  /// The caller's current selection (a segment or waypoint), or null to clear
  /// it.
  static const CollabSignalType selection = CollabSignalType('selection');

  /// The caller's cursor position on the map, or null to clear it.
  static const CollabSignalType cursor = CollabSignalType('cursor');

  /// A request to take the soft edit lock on an entity.
  static const CollabSignalType lockAcquire = CollabSignalType('lock.acquire');

  /// A release of the soft edit lock the caller holds on an entity.
  static const CollabSignalType lockRelease = CollabSignalType('lock.release');

  /// An uncommitted draft of an entity the caller is editing under its lock.
  static const CollabSignalType draftUpdate = CollabSignalType('draft.update');

  /// A clear of the caller's uncommitted draft for an entity.
  static const CollabSignalType draftClear = CollabSignalType('draft.clear');

  /// Reads a `CollabSignalType` from its wire value, which may be one this
  /// build has never seen.
  static CollabSignalType fromJson(core.Object? json) =>
      CollabSignalType(wire.string(json));
}
