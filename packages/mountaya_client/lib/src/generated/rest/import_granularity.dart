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

/// Segmentation granularity for an itinerary import. `auto` keeps the semantic
/// split on, which cuts a track where it turns back on itself; `single`
/// suppresses it, leaving only hard boundaries (separate tracks, time gaps,
/// dwell stops). A change in elevation splits nothing under either value.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ImportGranularity(core.String value)
    implements core.String {
  /// Keep the turnaround split on (the default).
  static const ImportGranularity auto = ImportGranularity('auto');

  /// Suppress the turnaround split; hard boundaries only.
  static const ImportGranularity single = ImportGranularity('single');

  /// Reads an `ImportGranularity` from its wire value, which may be one this
  /// build has never seen.
  static ImportGranularity fromJson(core.Object? json) =>
      ImportGranularity(wire.string(json));
}
