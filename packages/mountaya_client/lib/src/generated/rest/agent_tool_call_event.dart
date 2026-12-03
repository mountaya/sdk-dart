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
import 'agent_run_event.dart';
import 'agent_run_event_type.dart';
import 'agent_tool_call_target.dart';

/// Stream event asking the browser to execute one client tool. The caller runs
/// it and returns the outcome through the run's input endpoint as a
/// `tool-result` signal correlated by the same tool call id, within two
/// minutes. With no result by then the run gives the call up (`tool-abandoned`,
/// reason `timeout`) and carries on, and a later `tool-result` is accepted and
/// ignored.
final class AgentToolCallEvent implements AgentRunEvent {
  /// Creates an `AgentToolCallEvent` from the properties it is given.
  const AgentToolCallEvent({
    required this.tool_call_id,
    required this.name,
    required this.target,
    this.input,
    this.settled,
  });

  /// Always `tool-call` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type an
  /// agent run's stream can send.
  ///
  /// It is always `tool-call`, the value naming this member of its union, which
  /// the type writes itself.
  AgentRunEventType get type => AgentRunEventType.toolCall;

  /// The provider's tool-call id the result must quote back.
  final core.String tool_call_id;

  /// Name of the client tool to execute.
  final core.String name;

  /// Where this call runs, stated on the wire so a client branches on the field
  /// rather than inferring it from the event type. A client-side target is one
  /// the caller executes and answers with `postAgentRunInput`.
  final AgentToolCallTarget target;

  /// The model's raw arguments for the call, forwarded verbatim. The caller
  /// re-validates them against the tool's own schema before acting.
  final core.Map<core.String, core.Object?>? input;

  /// Whether the stream already holds this call's outcome. The server sets it
  /// on a replayed event only, one written from what the stream still holds
  /// before the live feed, when that replay also holds a `tool-result` or a
  /// `tool-abandoned` for the same tool call id. The caller neither runs a
  /// settled call nor answers it. A call replayed without the marker is still
  /// waiting: the caller runs it and answers it as it would a live one. Omitted
  /// when false.
  final core.bool? settled;

  /// Reads an `AgentToolCallEvent` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AgentToolCallEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentToolCallEvent(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      target: wire.field(map, 'target', AgentToolCallTarget.fromJson),
      input: wire.fieldOrNull(map, 'input', wire.mapOf(wire.any)),
      settled: wire.fieldOrNull(map, 'settled', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'name': name,
    'target': target,
    'input': ?input,
    'settled': ?settled,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentToolCallEvent &&
          other.tool_call_id == tool_call_id &&
          other.name == name &&
          other.target == target &&
          wire.same(other.input, input) &&
          other.settled == settled);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    tool_call_id,
    name,
    target,
    wire.hashOf(input),
    settled,
  ]);
}
