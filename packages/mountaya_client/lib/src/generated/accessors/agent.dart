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

import '../../transport/contracts/operation_caller.dart';
import 'agent_runs.dart';

/// The `agent` operations of the Map Studio API, one getter to a resource.
final class Agent {
  /// The `agent` operations, each called through the transport handed in.
  const Agent._(this._caller);

  final OperationCaller _caller;

  /// The `agent.runs` operations.
  AgentRuns get runs => agentRunsOf(_caller);
}

/// Returns the accessor `Agent` over [caller], the transport every one of its
/// operations is called through.
Agent agentOf(OperationCaller caller) => Agent._(caller);
