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

/// Stream event reporting that the run finished a turn and awaits the next user
/// message. The stream stays open: a follow-up message sent to the run's input
/// endpoint resumes the same conversation rather than starting a new run. The
/// run waits 30 minutes for it; with no message by then it completes, sending
/// `done` with the reason `completed`, and a later `user-message` is refused
/// with 409.
final class AgentAwaitingInputEvent implements AgentRunEvent {
  /// Creates an `AgentAwaitingInputEvent` from the properties it is given.
  const AgentAwaitingInputEvent();

  /// Always `awaiting-input` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `awaiting-input`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.awaitingInput;

  /// Reads an `AgentAwaitingInputEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentAwaitingInputEvent fromJson(core.Object? json) {
    wire.object(json);
    return const AgentAwaitingInputEvent();
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {'type': type};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) || other is AgentAwaitingInputEvent;

  @core.override
  core.int get hashCode => 'AgentAwaitingInputEvent'.hashCode;
}
