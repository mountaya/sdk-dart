// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A `WebhookEventObject` this build cannot read as any member it knows,
/// holding what arrived, which it writes back as it is.
final class UnknownWebhookEventObject implements WebhookEventObject {
  /// Holds [json], what arrived.
  const UnknownWebhookEventObject(this.json);

  /// What arrived.
  final core.Map<core.String, core.Object?> json;

  @core.override
  core.Map<core.String, core.Object?> toJson() => json;

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is UnknownWebhookEventObject && wire.same(other.json, json));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(json)]);
}
