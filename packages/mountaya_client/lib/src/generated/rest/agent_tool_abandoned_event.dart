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
import 'agent_tool_abandoned_reason.dart';

/// Stream event reporting that an outstanding call was given up on and the run
/// moved on without its answer: a client tool whose result did not arrive, or a
/// destructive server tool whose confirmation got no decision, each within two
/// minutes. The caller clears any pending UI for the call. It is not terminal:
/// the run continues with a synthesized failure in place of the missing answer.
/// For a confirmation, the tool did not run, and a `tool-result` carrying that
/// failure follows for the same tool call id.
final class AgentToolAbandonedEvent implements AgentRunEvent {
  /// Creates an `AgentToolAbandonedEvent` from the properties it is given.
  const AgentToolAbandonedEvent({required this.tool_call_id, this.reason});

  /// Always `tool-abandoned` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `tool-abandoned`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.toolAbandoned;

  /// The provider's tool-call id that was abandoned.
  final core.String tool_call_id;

  /// Why this ONE tool call was given up on. It is a per-call vocabulary rather
  /// than a terminal one: the run carries on, and its own ending is reported by
  /// `AgentDoneEvent`.
  final AgentToolAbandonedReason? reason;

  /// Reads an `AgentToolAbandonedEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentToolAbandonedEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentToolAbandonedEvent(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      reason: wire.fieldOrNull(
        map,
        'reason',
        AgentToolAbandonedReason.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'reason': ?reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentToolAbandonedEvent &&
          other.tool_call_id == tool_call_id &&
          other.reason == reason);

  @core.override
  core.int get hashCode => core.Object.hashAll([tool_call_id, reason]);
}
