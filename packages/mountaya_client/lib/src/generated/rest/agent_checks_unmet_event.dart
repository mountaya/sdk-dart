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

/// Stream event reporting that the run answered while success criteria its
/// retrieved skills promised are not backed by the workspace. It is
/// informational and never terminal: the answer stands, and the user decides
/// what to do with it.
final class AgentChecksUnmetEvent implements AgentRunEvent {
  /// Creates an `AgentChecksUnmetEvent` from the properties it is given.
  const AgentChecksUnmetEvent({required this.unmet});

  /// Always `checks-unmet` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `checks-unmet`, the value naming this member of its union,
  /// which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.checksUnmet;

  /// The authored description of each criterion that did not hold, phrased for
  /// the person reading the answer rather than as an internal state name.
  final core.List<core.String> unmet;

  /// Reads an `AgentChecksUnmetEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentChecksUnmetEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentChecksUnmetEvent(
      unmet: wire.field(map, 'unmet', wire.listOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'unmet': unmet,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentChecksUnmetEvent && wire.same(other.unmet, unmet));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(unmet)]);
}
