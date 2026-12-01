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

/// Publishable-key scope that can authorize a Data API field, as declared by
/// the @pkeyScope directive. The two are alternatives, never a pair: a key
/// reaches this API directly with DATA, or through Mountaya's MCP server with
/// MCP, and holding one grants nothing about the other.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const PkeyScope(core.String value) implements core.String {
  /// Query this API directly, sending the key and a session token yourself.
  static const PkeyScope data = PkeyScope('DATA');

  /// Reach this API through Mountaya's MCP server.
  static const PkeyScope mcp = PkeyScope('MCP');

  /// Reads a `PkeyScope` from its wire value, which may be one this build has
  /// never seen.
  static PkeyScope fromJson(core.Object? json) => PkeyScope(wire.string(json));
}
