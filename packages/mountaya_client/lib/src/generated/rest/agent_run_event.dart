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
import 'agent_awaiting_input_event.dart';
import 'agent_budget_exhausted_event.dart';
import 'agent_checks_unmet_event.dart';
import 'agent_confirm_required_event.dart';
import 'agent_done_event.dart';
import 'agent_error_event.dart';
import 'agent_message_delta_event.dart';
import 'agent_message_event.dart';
import 'agent_reconnect_event.dart';
import 'agent_tool_abandoned_event.dart';
import 'agent_tool_call_event.dart';
import 'agent_tool_result_event.dart';
import 'unknown_agent_run_event.dart';

/// One decoded frame off an agent run's event stream: the `data:` JSON of a
/// Server-Sent Events record, with the record's `event:` type repeated as the
/// `type` discriminator so the frame is self-describing once decoded.
///
/// It is the single source of the stream's vocabulary. The event kinds live in
/// AgentRunEventType, the run's terminal reason in AgentRunReason, and the
/// per-call abandon reason in AgentToolAbandonedReason, so none of the three
/// can drift from the others or from prose.
///
/// Each member names itself by its `type`. A member this build has never seen
/// decodes as `UnknownAgentRunEvent`, holding the object that arrived, so a
/// member the contract adds decodes in a build made before it and breaks no
/// `switch`.
abstract class AgentRunEvent {
  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson();

  /// Reads the member the object's `type` names, or an `UnknownAgentRunEvent`
  /// for one this build has never seen.
  static AgentRunEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return switch (map['type']) {
      'message-delta' => AgentMessageDeltaEvent.fromJson(map),
      'message' => AgentMessageEvent.fromJson(map),
      'tool-call' => AgentToolCallEvent.fromJson(map),
      'tool-result' => AgentToolResultEvent.fromJson(map),
      'confirm-required' => AgentConfirmRequiredEvent.fromJson(map),
      'tool-abandoned' => AgentToolAbandonedEvent.fromJson(map),
      'checks-unmet' => AgentChecksUnmetEvent.fromJson(map),
      'awaiting-input' => AgentAwaitingInputEvent.fromJson(map),
      'budget-exhausted' => AgentBudgetExhaustedEvent.fromJson(map),
      'error' => AgentErrorEvent.fromJson(map),
      'done' => AgentDoneEvent.fromJson(map),
      'reconnect' => AgentReconnectEvent.fromJson(map),
      _ => UnknownAgentRunEvent(map),
    };
  }
}
