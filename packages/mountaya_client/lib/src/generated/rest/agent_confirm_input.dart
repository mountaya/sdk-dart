// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'agent_run_input_params.dart';
import 'agent_run_input_type.dart';

/// Input signal approving or rejecting a destructive server tool the run gated
/// behind a confirmation.
final class AgentConfirmInput implements AgentRunInputParams {
  /// Creates an `AgentConfirmInput` from the properties it is given.
  const AgentConfirmInput({required this.tool_call_id, required this.approved});

  /// Always `confirm` on this input, and what the server routes the request
  /// body on. The enum carries every input an open run accepts.
  ///
  /// It is always `confirm`, the value naming this member of its union, which
  /// the type writes itself.
  AgentRunInputType get type => AgentRunInputType.confirm;

  /// The provider's tool-call id this decision applies to, as the
  /// `confirm-required` event carried it.
  final core.String tool_call_id;

  /// Whether the caller approved the destructive tool. A false value cancels
  /// the tool and reports the rejection back to the model.
  final core.bool approved;

  /// Reads an `AgentConfirmInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AgentConfirmInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentConfirmInput(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      approved: wire.field(map, 'approved', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'approved': approved,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentConfirmInput &&
          other.tool_call_id == tool_call_id &&
          other.approved == approved);

  @core.override
  core.int get hashCode => core.Object.hashAll([tool_call_id, approved]);
}
