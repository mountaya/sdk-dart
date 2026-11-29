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
import 'agent_run_reason.dart';

/// Stream event terminating a run that has finished, carrying how it ended. It
/// is the last frame on the stream and the signal to close the connection.
///
/// A run that fails publishes an `error` event first, naming what went wrong,
/// and then this one with the reason `failed`.
final class AgentDoneEvent implements AgentRunEvent {
  /// Creates an `AgentDoneEvent` from the properties it is given.
  const AgentDoneEvent({required this.reason});

  /// Always `done` on this event, and the value of the record's `event:` field.
  /// Branch on it to route the event; the enum carries every type an agent
  /// run's stream can send.
  ///
  /// It is always `done`, the value naming this member of its union, which the
  /// type writes itself.
  AgentRunEventType get type => AgentRunEventType.done;

  /// How the run ended. Every run that ends on its own emits this event, so
  /// this field is what tells a run that finished its work from one that was
  /// cut short. A run stopped from outside, which is what becomes of one still
  /// going after 24 hours, emits none: its stream, reopened, closes once it has
  /// replayed what it holds.
  final AgentRunReason reason;

  /// Reads an `AgentDoneEvent` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AgentDoneEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentDoneEvent(
      reason: wire.field(map, 'reason', AgentRunReason.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'reason': reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentDoneEvent && other.reason == reason);

  @core.override
  core.int get hashCode => core.Object.hashAll([reason]);
}
