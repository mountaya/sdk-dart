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
import 'agent_run_event.dart';
import 'agent_run_event_type.dart';

/// Stream event carrying the outcome of a tool call, server- or client-side,
/// for display. It mirrors back what the run recorded, so a caller that
/// executed the tool itself sees the same settled outcome the model did.
final class AgentToolResultEvent implements AgentRunEvent {
  /// Creates an `AgentToolResultEvent` from the properties it is given.
  const AgentToolResultEvent({
    required this.tool_call_id,
    required this.ok,
    this.summary,
    this.data,
    this.error,
  });

  /// Always `tool-result` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type an
  /// agent run's stream can send.
  ///
  /// It is always `tool-result`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.toolResult;

  /// The provider's tool-call id this outcome belongs to.
  final core.String tool_call_id;

  /// Whether the tool call succeeded. When false, the failure is in `error` and
  /// the run carries on rather than ending.
  final core.bool ok;

  /// Short human-readable line describing what the tool did, for the chat
  /// transcript. Omitted when the tool has nothing worth saying.
  final core.String? summary;

  /// The tool's structured result payload when ok is true.
  final core.Map<core.String, core.Object?>? data;

  /// The tool's failure message when ok is false.
  final core.String? error;

  /// Reads an `AgentToolResultEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentToolResultEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentToolResultEvent(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      ok: wire.field(map, 'ok', wire.boolean),
      summary: wire.fieldOrNull(map, 'summary', wire.string),
      data: wire.fieldOrNull(map, 'data', wire.mapOf(wire.any)),
      error: wire.fieldOrNull(map, 'error', wire.string),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'ok': ok,
    'summary': ?summary,
    'data': ?data,
    'error': ?error,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentToolResultEvent &&
          other.tool_call_id == tool_call_id &&
          other.ok == ok &&
          other.summary == summary &&
          wire.same(other.data, data) &&
          other.error == error);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    tool_call_id,
    ok,
    summary,
    wire.hashOf(data),
    error,
  ]);
}
