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

/// Stream event announcing that a destructive server tool is waiting for the
/// caller's confirmation before it runs. The caller answers through the run's
/// input endpoint with a `confirm` signal quoting the same tool call id, within
/// two minutes. With no decision by then the tool does not run: the call is
/// reported as `tool-abandoned` with the reason `timeout`, then as a failed
/// `tool-result`, and a later `confirm` is accepted and ignored.
final class AgentConfirmRequiredEvent implements AgentRunEvent {
  /// Creates an `AgentConfirmRequiredEvent` from the properties it is given.
  const AgentConfirmRequiredEvent({
    required this.tool_call_id,
    required this.name,
    this.settled,
  });

  /// Always `confirm-required` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `confirm-required`, the value naming this member of its
  /// union, which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.confirmRequired;

  /// The provider's tool-call id the confirmation decision answers.
  final core.String tool_call_id;

  /// Name of the server tool awaiting confirmation.
  final core.String name;

  /// Whether the stream already holds this confirmation's outcome. The server
  /// sets it on a replayed event only, one written from what the stream still
  /// holds before the live feed, when that replay also holds a `tool-result` or
  /// a `tool-abandoned` for the same tool call id. The caller does not ask
  /// about a settled confirmation again. One replayed without the marker is
  /// asked and answered as a live one, and that includes a confirmation the
  /// caller approved whose tool is still running, since the stream holds no
  /// outcome for it yet: a second `confirm` for that call is accepted and
  /// ignored, and the first decision stands. Omitted when false.
  final core.bool? settled;

  /// Reads an `AgentConfirmRequiredEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentConfirmRequiredEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentConfirmRequiredEvent(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      settled: wire.fieldOrNull(map, 'settled', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'name': name,
    'settled': ?settled,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentConfirmRequiredEvent &&
          other.tool_call_id == tool_call_id &&
          other.name == name &&
          other.settled == settled);

  @core.override
  core.int get hashCode => core.Object.hashAll([tool_call_id, name, settled]);
}
