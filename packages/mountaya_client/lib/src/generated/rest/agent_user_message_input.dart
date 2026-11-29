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
import 'agent_run_input_params.dart';
import 'agent_run_input_type.dart';

/// Input signal delivering a follow-up user message into a running
/// conversation.
final class AgentUserMessageInput implements AgentRunInputParams {
  /// Creates an `AgentUserMessageInput` from the properties it is given.
  const AgentUserMessageInput({required this.content});

  /// Always `user-message` on this input, and what the server routes the
  /// request body on. The enum carries every input an open run accepts.
  ///
  /// It is always `user-message`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunInputType get type => AgentRunInputType.userMessage;

  /// The user's message text. Bounded exactly like the message that opens a
  /// run: trimmed before validation, and capped because a signal payload joins
  /// the transcript the run replays on every continuation.
  final core.String content;

  /// Reads an `AgentUserMessageInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentUserMessageInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentUserMessageInput(
      content: wire.field(map, 'content', wire.string),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'content': content,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentUserMessageInput && other.content == content);

  @core.override
  core.int get hashCode => core.Object.hashAll([content]);
}
