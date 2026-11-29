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
