// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// Where a day's data usage was made. Only `api` and `mcp`, the organization's
/// own clients, count toward the Data API's per-minute limit, its monthly
/// allowance and its invoice. `studio-online` and `studio-embedded` are
/// Mountaya's own editors at work for the organization: they are recorded so
/// the organization can see them and are never counted, held instead to the
/// bounds the Data API states for them. A request made with a session token
/// minted for `studio-embedded` is `studio-embedded` only while the
/// organization holds Embedded Studio, and is recorded and counted as `api`
/// while it does not.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageDataSurface(core.String value)
    implements core.String {
  /// A request to the Data API under one of the organization's keys, with a
  /// session token minted for the `api` surface. Counted.
  static const UsageDataSurface api = UsageDataSurface('api');

  /// A request made through Mountaya's MCP server on the organization's behalf.
  /// Counted.
  static const UsageDataSurface mcp = UsageDataSurface('mcp');

  /// The work Map Studio in Mountaya's web application did for a person signed
  /// in to it, recorded under the organization the studio had open when that
  /// person is a member of it: the routing a Map Studio write made (a routed
  /// segment, an import preview and confirm, or a zone computed from a source)
  /// and the studio's own Data API requests. Never counted.
  static const UsageDataSurface studioOnline = UsageDataSurface(
    'studio-online',
  );

  /// The work an Embedded Studio did for the organization under one of its
  /// keys: the routing a Map Studio write made (a routed segment, an import
  /// preview and confirm, or a zone computed from a source), and every Data API
  /// request made with a session token minted for the `studio-embedded` surface
  /// while the organization holds Embedded Studio. Never counted.
  static const UsageDataSurface studioEmbedded = UsageDataSurface(
    'studio-embedded',
  );

  /// Reads a `UsageDataSurface` from its wire value, which may be one this
  /// build has never seen.
  static UsageDataSurface fromJson(core.Object? json) =>
      UsageDataSurface(wire.string(json));
}
