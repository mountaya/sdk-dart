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

/// Asks the run to finish; the run ends successfully with a `done` terminal
/// event.
final class AgentCloseInput implements AgentRunInputParams {
  /// Creates an `AgentCloseInput` from the properties it is given.
  const AgentCloseInput();

  /// Always `close` on this input, and what the server routes the request body
  /// on. The enum carries every input an open run accepts.
  ///
  /// It is always `close`, the value naming this member of its union, which the
  /// type writes itself.
  AgentRunInputType get type => AgentRunInputType.close;

  /// Reads an `AgentCloseInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AgentCloseInput fromJson(core.Object? json) {
    wire.object(json);
    return const AgentCloseInput();
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {'type': type};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) || other is AgentCloseInput;

  @core.override
  core.int get hashCode => 'AgentCloseInput'.hashCode;
}
