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

/// Why an outstanding call was given up on: a client tool whose result never
/// arrived, or a destructive server tool whose confirmation got no decision.
/// This is a per-call vocabulary, distinct from AgentRunReason: it says why ONE
/// tool call was abandoned, not how the run ended. A run survives an abandoned
/// call.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentToolAbandonedReason(core.String value)
    implements core.String {
  /// The two-minute await window elapsed with no answer, which usually means
  /// the browser went away, the tool hung, or nobody answered the confirmation
  /// prompt.
  static const AgentToolAbandonedReason timeout = AgentToolAbandonedReason(
    'timeout',
  );

  /// The run was asked to finish while a client tool call was still
  /// outstanding, which is the user's own doing and is not a fault. A
  /// confirmation cut short the same way reports `timeout`.
  static const AgentToolAbandonedReason closed = AgentToolAbandonedReason(
    'closed',
  );

  /// Reads an `AgentToolAbandonedReason` from its wire value, which may be one
  /// this build has never seen.
  static AgentToolAbandonedReason fromJson(core.Object? json) =>
      AgentToolAbandonedReason(wire.string(json));
}
