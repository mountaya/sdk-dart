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

import 'billing_info_field.dart';
import 'webhook_event_object.dart';

/// An organization's billing information as a webhook event carries it: whose
/// it is, and which of its parts the change wrote. What invoices are addressed
/// to is never carried: `getOrganizationBillingInfo` reads it.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class BillingInfoEventObject implements WebhookEventObject {
  /// Creates a `BillingInfoEventObject` from the properties it is given.
  const BillingInfoEventObject({
    required this.organization_id,
    required this.fields,
  });

  /// The kind of object this is, always `organization.billing.info`: the family
  /// of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.billing.info`, the value naming this member of
  /// its union, which the type writes itself.
  core.String get object => 'organization.billing.info';

  /// Identifier of the organization the billing information belongs to.
  final core.String organization_id;

  /// The parts of the billing information the change wrote, each once. A part
  /// written with the value it already held is listed too.
  final core.List<BillingInfoField> fields;

  /// Reads a `BillingInfoEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static BillingInfoEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingInfoEventObject(
      organization_id: wire.field(map, 'organization_id', wire.string),
      fields: wire.field(map, 'fields', wire.listOf(BillingInfoField.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'organization_id': organization_id,
    'fields': fields,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingInfoEventObject &&
          other.organization_id == organization_id &&
          wire.same(other.fields, fields));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([organization_id, wire.hashOf(fields)]);
}
