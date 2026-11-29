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

/// The family of a lockable collaboration entity. Each collaboration session
/// guards the kinds its resource's writes check, and only those: an itinerary's
/// session its segments, segment groups and waypoints, and a zone's session the
/// zone itself. A lock or draft signal naming a kind its session does not guard
/// is refused with `400` at `["entity", "kind"]` and takes no lock.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabEntityKind(core.String value)
    implements core.String {
  /// A segment of an itinerary, locked in that itinerary's session.
  static const CollabEntityKind segment = CollabEntityKind('segment');

  /// A group of consecutive segments of an itinerary, locked in that
  /// itinerary's session.
  static const CollabEntityKind segmentGroup = CollabEntityKind(
    'segment-group',
  );

  /// A waypoint of an itinerary, locked in that itinerary's session.
  static const CollabEntityKind waypoint = CollabEntityKind('waypoint');

  /// A zone, locked in that zone's own session.
  static const CollabEntityKind zone = CollabEntityKind('zone');

  /// Reads a `CollabEntityKind` from its wire value, which may be one this
  /// build has never seen.
  static CollabEntityKind fromJson(core.Object? json) =>
      CollabEntityKind(wire.string(json));
}
