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
import 'agent_budget_dimension.dart';
import 'agent_run_event.dart';
import 'agent_run_event_type.dart';

/// Stream event reporting that a per-run budget was reached and the run will
/// not continue. The terminal `done` event follows it with the
/// `budget-exhausted` reason.
final class AgentBudgetExhaustedEvent implements AgentRunEvent {
  /// Creates an `AgentBudgetExhaustedEvent` from the properties it is given.
  const AgentBudgetExhaustedEvent({required this.reason});

  /// Always `budget-exhausted` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type an agent run's stream can send.
  ///
  /// It is always `budget-exhausted`, the value naming this member of its
  /// union, which the type writes itself.
  AgentRunEventType get type => AgentRunEventType.budgetExhausted;

  /// Which of the run's two budget ceilings was reached, its 24 provider turns
  /// or its $5.00 of estimated spend. It is the detail behind this event, not
  /// the run's terminal reason: that one is always `budget-exhausted` when this
  /// arrives.
  final AgentBudgetDimension reason;

  /// Reads an `AgentBudgetExhaustedEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentBudgetExhaustedEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentBudgetExhaustedEvent(
      reason: wire.field(map, 'reason', AgentBudgetDimension.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'reason': reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentBudgetExhaustedEvent && other.reason == reason);

  @core.override
  core.int get hashCode => core.Object.hashAll([reason]);
}
