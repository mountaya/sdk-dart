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

/// The former value of each field an `organization.webhook_endpoint.updated`
/// event's change moved, as its `data.previous_attributes` carries them, each
/// typed as `WebhookEndpointEventObject` types it.
final class OrganizationWebhookEndpointUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const OrganizationWebhookEndpointUpdatedPreviousAttributes({
    this.host,
    this.moved = const {},
  });

  /// The host of the URL Mountaya delivers the endpoint's events to, with its
  /// port when the URL names one: never its path, its query or the credentials
  /// it may carry, which a receiver's URL often uses as its secret.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? host;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static OrganizationWebhookEndpointUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return OrganizationWebhookEndpointUpdatedPreviousAttributes(
      host: wire.fieldOrNull(map, 'host', wire.string),
      moved: wire.keysOf(map, ['host']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('host')) 'host': host,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationWebhookEndpointUpdatedPreviousAttributes &&
          other.host == host &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([host, wire.hashOf(moved)]);
}
