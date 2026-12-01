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

/// The per-run budget ceiling an agent run reached. It names which limit was
/// hit, and is distinct from the run's terminal reason, which is always
/// `budget-exhausted` when one of these is reported.
///
/// Every run carries both ceilings: 24 provider turns, and $5.00 of estimated
/// spend on the organization's AI provider. Both are checked before each turn,
/// so the turn that crosses the spend ceiling completes and the run stops
/// before the next one.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentBudgetDimension(core.String value)
    implements core.String {
  /// The run reached its ceiling of 24 provider turns.
  static const AgentBudgetDimension turns = AgentBudgetDimension('turns');

  /// The run reached its ceiling of $5.00 of estimated spend, which prices each
  /// token bucket (fresh input, both prompt-cache buckets, and output) at its
  /// own rate.
  static const AgentBudgetDimension cost = AgentBudgetDimension('cost');

  /// Reads an `AgentBudgetDimension` from its wire value, which may be one this
  /// build has never seen.
  static AgentBudgetDimension fromJson(core.Object? json) =>
      AgentBudgetDimension(wire.string(json));
}
