// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;

/// The former value of each field an
/// `organization.billing.subscription.updated` event's change moved, as its
/// `data.previous_attributes` carries them, each typed as
/// `OrganizationSubscriptionEventObject` types it.
final class OrganizationBillingSubscriptionUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const OrganizationBillingSubscriptionUpdatedPreviousAttributes({
    this.status,
    this.cancel_at_period_end,
    this.current_period_end_at,
    this.moved = const {},
  });

  /// The subscription's status once this change was made.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final admin_schema.SubscriptionStatus? status;

  /// Whether the subscription ends when its current period does.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.bool? cancel_at_period_end;

  /// When the subscription's current period ends.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.DateTime? current_period_end_at;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static OrganizationBillingSubscriptionUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return OrganizationBillingSubscriptionUpdatedPreviousAttributes(
      status: wire.fieldOrNull(
        map,
        'status',
        admin_schema.SubscriptionStatus.fromJson,
      ),
      cancel_at_period_end: wire.fieldOrNull(
        map,
        'cancel_at_period_end',
        wire.boolean,
      ),
      current_period_end_at: wire.fieldOrNull(
        map,
        'current_period_end_at',
        wire.dateTime,
      ),
      moved: wire.keysOf(map, [
        'status',
        'cancel_at_period_end',
        'current_period_end_at',
      ]),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('status')) 'status': status,
    if (moved.contains('cancel_at_period_end'))
      'cancel_at_period_end': cancel_at_period_end,
    if (moved.contains('current_period_end_at'))
      'current_period_end_at': wire.orNull(
        current_period_end_at,
        wire.writeDateTime,
      ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationBillingSubscriptionUpdatedPreviousAttributes &&
          other.status == status &&
          other.cancel_at_period_end == cancel_at_period_end &&
          other.current_period_end_at == current_period_end_at &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    status,
    cancel_at_period_end,
    current_period_end_at,
    wire.hashOf(moved),
  ]);
}
