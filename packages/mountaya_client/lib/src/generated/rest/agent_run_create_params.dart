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
import 'agent_client_tool_manifest.dart';
import 'agent_run_profile.dart';

/// Parameters for starting a new agent run. They are read once, when the run is
/// created, and the run keeps them for its whole life: the `id` of the
/// `AgentRun` returned addresses that run on every later call. A start is made
/// at most once per `Idempotency-Key`, which is how a retried start resolves to
/// the run the first one began.
final class AgentRunCreateParams {
  /// Creates an `AgentRunCreateParams` from the properties it is given.
  const AgentRunCreateParams({
    required this.message,
    required this.organization_id,
    this.profile,
    this.client_tools,
    this.server_tools,
    this.context,
  });

  /// The user's first message that opens the conversation. It is trimmed before
  /// it is validated, so a message of only whitespace is rejected: it would
  /// otherwise start a run and spend a provider turn on nothing. The upper
  /// bound exists because this message is kept for the run's whole life and
  /// replayed on every continuation.
  final core.String message;

  /// The organization the run belongs to, which owns the resource the co-pilot
  /// is opened on. It must be the key's organization. The user the session
  /// token names must hold a write role in it, and its AI provider
  /// configuration is what drives the model.
  final core.String organization_id;

  /// Which prompt profile to seed the run with. The agent serves several
  /// surfaces and each has to be told which tools it actually holds, so this is
  /// chosen at creation and fixed for the life of the run. Omitted, it is
  /// `studio`.
  ///
  /// Left out, the server applies the default the contract states.
  final AgentRunProfile? profile;

  /// The browser's contextual client-tool schemas for this run. Merged with the
  /// server tools into the schema list handed to the model; a client tool may
  /// not shadow a server tool.
  ///
  /// The bound sits above the whole agent-visible client registry, so no routed
  /// set a caller can legitimately build is refused. It exists because the
  /// manifest is kept for the run's whole life and replayed on every
  /// continuation: an unbounded array here grows without limit for as long as
  /// the run lasts. Over the bound is a validation error, never a truncation.
  final core.List<AgentClientToolManifest>? client_tools;

  /// Names of the server tools the routed surfaces permit for this run.
  /// Omitted, the model sees every server tool; present, the schema list handed
  /// to the model carries only the named ones. Names that are not server tools
  /// are ignored, so the caller may pass its whole routed tool set. Advisory
  /// over what the model can SEE, exactly like the client manifest; execution
  /// authorization is unchanged.
  ///
  /// It carries the routed name set verbatim rather than the server tools
  /// alone, each name in the client tool name's form, at most 64 characters.
  ///
  /// Under a publishable key a run calls no server tool: what a server tool
  /// reads and computes is the Data API's, which the key's own `data` scope
  /// answers for. A non-empty list is then a `400` naming `server_tools`.
  final core.List<core.String>? server_tools;

  /// The caller's point-in-time studio snapshot, captured once by the browser
  /// at run start (active itinerary, current selection, enabled overlays,
  /// viewport, unit/locale preferences, and the available-overlay catalog). Its
  /// inner shape is not typed here (the client that builds it owns that), and
  /// it is passed through as sent with one exception: the overlay list at
  /// `catalog.overlays` is dropped, since the model can list overlays itself.
  /// It is surfaced to the model as a read-only system message seeding the
  /// transcript, so the run starts knowing the current UI state. It is never
  /// re-read mid-run. At most 32 top-level fields and 32 KiB as sent; over
  /// either is a `400` naming `context`.
  final core.Map<core.String, core.Object?>? context;

  /// Reads an `AgentRunCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentRunCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentRunCreateParams(
      message: wire.field(map, 'message', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      profile: wire.fieldOrNull(map, 'profile', AgentRunProfile.fromJson),
      client_tools: wire.fieldOrNull(
        map,
        'client_tools',
        wire.listOf(AgentClientToolManifest.fromJson),
      ),
      server_tools: wire.fieldOrNull(
        map,
        'server_tools',
        wire.listOf(wire.string),
      ),
      context: wire.fieldOrNull(map, 'context', wire.mapOf(wire.any)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'message': message,
    'organization_id': organization_id,
    'profile': ?profile,
    'client_tools': ?wire.orNull(
      client_tools,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'server_tools': ?server_tools,
    'context': ?context,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentRunCreateParams &&
          other.message == message &&
          other.organization_id == organization_id &&
          other.profile == profile &&
          wire.same(other.client_tools, client_tools) &&
          wire.same(other.server_tools, server_tools) &&
          wire.same(other.context, context));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    message,
    organization_id,
    profile,
    wire.hashOf(client_tools),
    wire.hashOf(server_tools),
    wire.hashOf(context),
  ]);
}
