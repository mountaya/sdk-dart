// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// What a webhook event says about its object.
final class WebhookEventData {
  /// Creates a `WebhookEventData` from the properties it is given.
  const WebhookEventData({required this.object, this.previous_attributes});

  /// The object once the change was made, as lean as its kind allows:
  /// identifiers and bounded figures, never geometry, a file or a credential.
  /// For a type ending in `deleted`, `revoked`, `removed` or `detached`, the
  /// object as it was, its `status` and every other member included. Where the
  /// object carries a `version`, a delete is its last version change: the
  /// `deleted` event carries a version past the last the object held, so a
  /// receiver that applies an event only when its `version` is newer applies
  /// the delete too, and never an event that arrives after it. Its `object`
  /// names its kind, which is the family of the event's type.
  final WebhookEventObject object;

  /// The fields of `data.object` the change moved, each with the value it held
  /// before. Present on the types whose entry in `webhooks` says so, such as
  /// `organization.member.updated`, which carries the member's former `role`. A
  /// field that did not move is not in it.
  final core.Map<core.String, core.Object?>? previous_attributes;

  /// Reads a `WebhookEventData` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WebhookEventData fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEventData(
      object: wire.field(map, 'object', WebhookEventObject.fromJson),
      previous_attributes: wire.fieldOrNull(
        map,
        'previous_attributes',
        wire.mapOf(wire.any),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'object': object.toJson(),
    'previous_attributes': ?previous_attributes,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEventData &&
          other.object == object &&
          wire.same(other.previous_attributes, previous_attributes));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([object, wire.hashOf(previous_attributes)]);
}
