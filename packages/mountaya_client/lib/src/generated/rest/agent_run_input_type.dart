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

/// Discriminator for the kind of input signal sent into a running agent run.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentRunInputType(core.String value)
    implements core.String {
  /// A follow-up user message delivered into the conversation.
  static const AgentRunInputType userMessage = AgentRunInputType(
    'user-message',
  );

  /// The outcome of a browser-executed client tool, correlated by tool call id.
  static const AgentRunInputType toolResult = AgentRunInputType('tool-result');

  /// An approval or rejection of a destructive server tool gated behind a
  /// confirmation.
  static const AgentRunInputType confirm = AgentRunInputType('confirm');

  /// A request that the run finish.
  static const AgentRunInputType close = AgentRunInputType('close');

  /// A replacement of the run's contextual client-tool manifest.
  static const AgentRunInputType manifestUpdate = AgentRunInputType(
    'manifest-update',
  );

  /// Reads an `AgentRunInputType` from its wire value, which may be one this
  /// build has never seen.
  static AgentRunInputType fromJson(core.Object? json) =>
      AgentRunInputType(wire.string(json));
}
