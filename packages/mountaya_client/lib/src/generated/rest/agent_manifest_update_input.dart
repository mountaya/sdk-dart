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
import 'agent_client_tool_manifest.dart';
import 'agent_run_input_params.dart';
import 'agent_run_input_type.dart';

/// Input signal replacing the run's contextual client-tool manifest. The
/// browser routes a narrower set of tools to the model as the task moves
/// (terrain tools while measuring a slope, editing tools once an edit is
/// armed), and sends this when that set changes, so the model chooses among a
/// coherent handful instead of the whole registry. The new manifest applies
/// from the next provider turn and replaces the previous one wholesale; it
/// never widens what the run may execute, which stays gated by the caller's
/// capabilities.
final class AgentManifestUpdateInput implements AgentRunInputParams {
  /// Creates an `AgentManifestUpdateInput` from the properties it is given.
  const AgentManifestUpdateInput({
    required this.client_tools,
    this.server_tools,
  });

  /// Always `manifest-update` on this input, and what the server routes the
  /// request body on. The enum carries every input an open run accepts.
  ///
  /// It is always `manifest-update`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunInputType get type => AgentRunInputType.manifestUpdate;

  /// The browser's client-tool schemas from this point on. Merged with the
  /// server tools into the schema list handed to the model; a client tool may
  /// not shadow a server tool. An empty array leaves the model with the server
  /// tools alone.
  ///
  /// The bound matches the one on a run's opening manifest and matters more
  /// here: this call is repeatable, and every update replaces the manifest the
  /// run replays on every continuation. Over the bound is a validation error,
  /// never a truncation.
  final core.List<AgentClientToolManifest> client_tools;

  /// Names of the server tools the routed surfaces permit from this point on.
  /// Omitted, the server-tool set is unchanged; present, the schema list handed
  /// to the model carries only the named server tools from the next turn. Names
  /// that are not server tools are ignored, so the caller may pass its whole
  /// routed tool set, each name in the client tool name's form, at most 64
  /// characters. Advisory over what the model can SEE, never over what may run.
  /// Under a publishable key a run calls no server tool, and a non-empty list
  /// is a `400` naming `server_tools`.
  final core.List<core.String>? server_tools;

  /// Reads an `AgentManifestUpdateInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentManifestUpdateInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentManifestUpdateInput(
      client_tools: wire.field(
        map,
        'client_tools',
        wire.listOf(AgentClientToolManifest.fromJson),
      ),
      server_tools: wire.fieldOrNull(
        map,
        'server_tools',
        wire.listOf(wire.string),
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'client_tools': [for (final e0 in client_tools) e0.toJson()],
    'server_tools': ?server_tools,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentManifestUpdateInput &&
          wire.same(other.client_tools, client_tools) &&
          wire.same(other.server_tools, server_tools));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(client_tools),
    wire.hashOf(server_tools),
  ]);
}
