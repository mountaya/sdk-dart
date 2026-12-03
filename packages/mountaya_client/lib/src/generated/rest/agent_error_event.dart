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
import 'agent_error_code.dart';
import 'agent_run_event.dart';
import 'agent_run_event_type.dart';

/// Stream event carrying a turn-level error surfaced to the caller. The message
/// is safe for display and carries no internal detail.
///
/// It is published only as the run ends: the terminal `done` follows it, with
/// the reason `rate-limited`, `looping` or `failed`. A client shows the message
/// and reads how the run ended from that `done`.
final class AgentErrorEvent implements AgentRunEvent {
  /// Creates an `AgentErrorEvent` from the properties it is given.
  const AgentErrorEvent({required this.message, required this.code});

  /// Always `error` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type an
  /// agent run's stream can send.
  ///
  /// It is always `error`, the value naming this member of its union, which the
  /// type writes itself.
  AgentRunEventType get type => AgentRunEventType.error;

  /// Display-safe description of what went wrong.
  ///
  /// Unbounded, and not the same kind of value as the 1..4000 `message` a
  /// caller sends to open a run: that one is a prompt this bounds before it is
  /// paid for, this one is a fault report written by the server. Render it and
  /// branch on `code`.
  final core.String message;

  /// Machine-readable error tag the caller branches on. Always present: an
  /// error with no more specific tag carries `run-failed`.
  final AgentErrorCode code;

  /// Reads an `AgentErrorEvent` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AgentErrorEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentErrorEvent(
      message: wire.field(map, 'message', wire.string),
      code: wire.field(map, 'code', AgentErrorCode.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'message': message,
    'code': code,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentErrorEvent &&
          other.message == message &&
          other.code == code);

  @core.override
  core.int get hashCode => core.Object.hashAll([message, code]);
}
