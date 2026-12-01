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
import 'collab_signal_params.dart';

/// A `CollabSignalParams` this build cannot read as any member it knows,
/// holding what arrived, which it writes back as it is.
final class UnknownCollabSignalParams implements CollabSignalParams {
  /// Holds [json], what arrived.
  const UnknownCollabSignalParams(this.json);

  /// What arrived.
  final core.Map<core.String, core.Object?> json;

  @core.override
  core.Map<core.String, core.Object?> toJson() => json;

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is UnknownCollabSignalParams && wire.same(other.json, json));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(json)]);
}
