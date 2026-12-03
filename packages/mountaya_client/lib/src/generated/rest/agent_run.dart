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
import 'agent_run_profile.dart';

/// An agent run that `postAgentRun` started. The run itself happens after the
/// answer: its events are read from `getAgentRunEvents`, which opens on the
/// run's `id`.
final class AgentRun {
  /// Creates an `AgentRun` from the properties it is given.
  const AgentRun({
    required this.id,
    required this.organization_id,
    required this.profile,
    required this.created_at,
  });

  /// Identifier of the run, the `run_id` `postAgentRunInput`,
  /// `getAgentRunEvents` and `postAgentRunFeedback` take.
  final core.String id;

  /// The organization the run belongs to, the one the request named.
  final core.String organization_id;

  /// The prompt profile the run was seeded with, fixed for its whole life.
  final AgentRunProfile profile;

  /// When the run was started.
  final core.DateTime created_at;

  /// Reads an `AgentRun` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static AgentRun fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentRun(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      profile: wire.field(map, 'profile', AgentRunProfile.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'organization_id': organization_id,
    'profile': profile,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentRun &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.profile == profile &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([id, organization_id, profile, created_at]);
}
