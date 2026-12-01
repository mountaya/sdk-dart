// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'agent_run_feedback_rating.dart';

/// Explicit user feedback on one assistant message in an agent run: the thumb
/// the user pressed.
///
/// It carries no message content, only which message was rated and how,
/// matching the metadata-only contract of the rest of the agent telemetry.
final class AgentRunFeedbackParams {
  /// Creates an `AgentRunFeedbackParams` from the properties it is given.
  const AgentRunFeedbackParams({
    required this.rating,
    required this.message_index,
  });

  /// The thumb being recorded against the assistant message named by
  /// `message_index`.
  final AgentRunFeedbackRating rating;

  /// Zero-based index of the rated assistant message within the run's
  /// conversation. A run carries several answers, and a rating on the third is
  /// not a verdict on the first.
  ///
  /// Bounded at both ends: an index outside 0-65535 is rejected rather than
  /// accepted and applied to a different answer than the one rated.
  final core.int message_index;

  /// Reads an `AgentRunFeedbackParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentRunFeedbackParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentRunFeedbackParams(
      rating: wire.field(map, 'rating', AgentRunFeedbackRating.fromJson),
      message_index: wire.field(map, 'message_index', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'rating': rating,
    'message_index': message_index,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentRunFeedbackParams &&
          other.rating == rating &&
          other.message_index == message_index);

  @core.override
  core.int get hashCode => core.Object.hashAll([rating, message_index]);
}
