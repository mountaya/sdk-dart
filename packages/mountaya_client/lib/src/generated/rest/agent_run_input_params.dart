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
import 'agent_close_input.dart';
import 'agent_confirm_input.dart';
import 'agent_manifest_update_input.dart';
import 'agent_tool_result_input.dart';
import 'agent_user_message_input.dart';
import 'unknown_agent_run_input_params.dart';

/// Parameters for an input signal sent into a running agent run. The concrete
/// shape is selected by the `type` discriminator: a follow-up user message, a
/// client tool result, a confirmation decision, a request that the run finish,
/// or a replacement of the run's client-tool manifest.
///
/// Each member names itself by its `type`. A member this build has never seen
/// decodes as `UnknownAgentRunInputParams`, holding the object that arrived, so
/// a member the contract adds decodes in a build made before it and breaks no
/// `switch`.
abstract class AgentRunInputParams {
  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson();

  /// Reads the member the object's `type` names, or an
  /// `UnknownAgentRunInputParams` for one this build has never seen.
  static AgentRunInputParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return switch (map['type']) {
      'user-message' => AgentUserMessageInput.fromJson(map),
      'tool-result' => AgentToolResultInput.fromJson(map),
      'confirm' => AgentConfirmInput.fromJson(map),
      'close' => AgentCloseInput.fromJson(map),
      'manifest-update' => AgentManifestUpdateInput.fromJson(map),
      _ => UnknownAgentRunInputParams(map),
    };
  }
}
