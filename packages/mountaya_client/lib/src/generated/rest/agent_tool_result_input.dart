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
import 'agent_tool_error_code.dart';

/// Input signal returning a browser-executed client tool's outcome to the run.
/// The tool call id correlates it with the model's original tool call.
final class AgentToolResultInput implements AgentRunInputParams {
  /// Creates an `AgentToolResultInput` from the properties it is given.
  const AgentToolResultInput({
    required this.tool_call_id,
    required this.ok,
    this.result,
    this.error,
    this.recovery,
    this.code,
  });

  /// Always `tool-result` on this input, and what the server routes the request
  /// body on. The enum carries every input an open run accepts.
  ///
  /// It is always `tool-result`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunInputType get type => AgentRunInputType.toolResult;

  /// The provider's tool-call id this result answers, as the `tool-call` event
  /// carried it.
  final core.String tool_call_id;

  /// Whether the client tool succeeded.
  final core.bool ok;

  /// The client tool's structured result payload when ok is true, at most 64
  /// top-level fields and 64 KiB as sent.
  final core.Map<core.String, core.Object?>? result;

  /// The client tool's failure message when ok is false, at most 2000
  /// characters.
  final core.String? error;

  /// What the model should do about this specific failure of this specific
  /// tool, taken from the tool's playbook entry. It rides the failing result
  /// rather than the system prompt so it costs nothing for the failure codes
  /// that never fire, and arrives at the one moment it is actionable. Absent
  /// when the playbook has no entry for the tool and code pair. At most 2000
  /// characters.
  final core.String? recovery;

  /// Machine-readable failure code the browser bus emits alongside error when
  /// ok is false. The run copies it onto the tool result so the model can
  /// branch on the kind of failure without parsing the human-readable message.
  /// Omitted on success.
  final AgentToolErrorCode? code;

  /// Reads an `AgentToolResultInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentToolResultInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentToolResultInput(
      tool_call_id: wire.field(map, 'tool_call_id', wire.string),
      ok: wire.field(map, 'ok', wire.boolean),
      result: wire.fieldOrNull(map, 'result', wire.mapOf(wire.any)),
      error: wire.fieldOrNull(map, 'error', wire.string),
      recovery: wire.fieldOrNull(map, 'recovery', wire.string),
      code: wire.fieldOrNull(map, 'code', AgentToolErrorCode.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'tool_call_id': tool_call_id,
    'ok': ok,
    'result': ?result,
    'error': ?error,
    'recovery': ?recovery,
    'code': ?code,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentToolResultInput &&
          other.tool_call_id == tool_call_id &&
          other.ok == ok &&
          wire.same(other.result, result) &&
          other.error == error &&
          other.recovery == recovery &&
          other.code == code);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    tool_call_id,
    ok,
    wire.hashOf(result),
    error,
    recovery,
    code,
  ]);
}
