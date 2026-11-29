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

/// Machine-readable terminal reason recorded on a run's result, describing how
/// the run ended.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentRunReason(core.String value) implements core.String {
  /// The conversation went quiet, no user message arriving within 30 minutes of
  /// the run's last answer, and the run completed.
  static const AgentRunReason completed = AgentRunReason('completed');

  /// The caller asked the run to finish and it ended successfully.
  static const AgentRunReason closed = AgentRunReason('closed');

  /// A provider error, or an error in another step of the run, survived its
  /// retries and failed the run.
  static const AgentRunReason failed = AgentRunReason('failed');

  /// A per-run ceiling, 24 provider turns or $5.00 of estimated spend, was
  /// reached and the run stopped.
  static const AgentRunReason budgetExhausted = AgentRunReason(
    'budget-exhausted',
  );

  /// The provider was rate limited (429) and the run stopped. The run is over;
  /// after a short wait start a new run.
  static const AgentRunReason rateLimited = AgentRunReason('rate-limited');

  /// The model repeated the same tool call with the same arguments after being
  /// told to change approach, so the run stopped rather than burning its budget
  /// on a loop.
  static const AgentRunReason looping = AgentRunReason('looping');

  /// Reads an `AgentRunReason` from its wire value, which may be one this build
  /// has never seen.
  static AgentRunReason fromJson(core.Object? json) =>
      AgentRunReason(wire.string(json));
}
