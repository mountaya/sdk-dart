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

/// Machine-readable tag on an agent run's error event, naming what went wrong
/// so a caller can branch on it rather than on display text.
///
/// It is a per-error vocabulary, not the run's terminal reason: a run whose
/// error code is `ai-provider-not-configured` ends with the `failed` terminal
/// reason.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentErrorCode(core.String value) implements core.String {
  /// The provider rate limited the run (429). The run is over; after a short
  /// wait start a new run.
  static const AgentErrorCode rateLimited = AgentErrorCode('rate-limited');

  /// The organization has no AI provider credential configured, so no turn can
  /// run.
  static const AgentErrorCode aiProviderNotConfigured = AgentErrorCode(
    'ai-provider-not-configured',
  );

  /// A provider call failed with a message safe to show; the run stopped.
  static const AgentErrorCode providerFailed = AgentErrorCode(
    'provider-failed',
  );

  /// A fault other than a provider call ended the run; the message is a fixed
  /// generic line carrying no internal detail.
  static const AgentErrorCode runFailed = AgentErrorCode('run-failed');

  /// The model repeated the same tool call with the same arguments after being
  /// told to change approach, so the run stopped rather than spending its
  /// budget on a loop.
  static const AgentErrorCode looping = AgentErrorCode('looping');

  /// The member who started the run holds no write role in the organization it
  /// acts in, or that organization does not hold Map Studio, so the run stopped
  /// before its next turn.
  static const AgentErrorCode accessRevoked = AgentErrorCode('access-revoked');

  /// Reads an `AgentErrorCode` from its wire value, which may be one this build
  /// has never seen.
  static AgentErrorCode fromJson(core.Object? json) =>
      AgentErrorCode(wire.string(json));
}
