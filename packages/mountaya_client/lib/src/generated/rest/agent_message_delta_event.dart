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

/// Stream event carrying one incremental piece of streamed assistant text, a
/// live preview of the turn's answer. Deltas are best-effort: one can be lost,
/// they are never replayed, and a turn the server retries may stream only part
/// of its text, or none, so they need not add up to the final text. The
/// matching `message` event carries that text in full and is authoritative: a
/// client that renders deltas live replaces them with it rather than rendering
/// both.
final class AgentMessageDeltaEvent implements AgentRunEvent {
  /// Creates an `AgentMessageDeltaEvent` from the properties it is given.
  const AgentMessageDeltaEvent({required this.text});

  /// Always `message-delta` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `message-delta`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.messageDelta;

  /// The next piece of assistant text.
  final core.String text;

  /// Reads an `AgentMessageDeltaEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentMessageDeltaEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentMessageDeltaEvent(text: wire.field(map, 'text', wire.string));
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {'type': type, 'text': text};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentMessageDeltaEvent && other.text == text);

  @core.override
  core.int get hashCode => core.Object.hashAll([text]);
}
