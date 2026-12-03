// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The usage dimension a metered subscription line reports against. It names
/// what is counted, not what is allowed: a dimension appearing here says the
/// line is billed on recorded usage, and says nothing about any ceiling.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const MeterDimension(core.String value) implements core.String {
  /// Tile API requests. The Tile API is granted by an organization's agreement
  /// with Mountaya, so no subscription an operation in this contract opens
  /// carries a line on it, and only one Mountaya arranged separately does.
  static const MeterDimension tiles = MeterDimension('tiles');

  /// Data API requests, the MCP server's included, which the Data API
  /// subscription bills by the month.
  static const MeterDimension data = MeterDimension('data');

  /// Reads a `MeterDimension` from its wire value, which may be one this build
  /// has never seen.
  static MeterDimension fromJson(core.Object? json) =>
      MeterDimension(wire.string(json));
}
