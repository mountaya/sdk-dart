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

/// Prompt profile a run is seeded with. The agent serves more than one surface,
/// and each needs to be told about the tools it actually holds: seeding a
/// camera director with the studio co-pilot's prompt teaches it a world it
/// cannot act on, which costs tokens and invites it to claim capabilities it
/// lacks. Omitted means the full studio co-pilot.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentRunProfile(core.String value) implements core.String {
  /// The full studio co-pilot: itineraries, segments, zones, overlays, and the
  /// Data API.
  static const AgentRunProfile studio = AgentRunProfile('studio');

  /// A camera director, scoped to the Camera Plan vocabulary.
  static const AgentRunProfile videoDirector = AgentRunProfile(
    'video-director',
  );

  /// Reads an `AgentRunProfile` from its wire value, which may be one this
  /// build has never seen.
  static AgentRunProfile fromJson(core.Object? json) =>
      AgentRunProfile(wire.string(json));
}
