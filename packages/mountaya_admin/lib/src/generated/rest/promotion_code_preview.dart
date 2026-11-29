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

/// What a promotion code would be worth to this organization, so a client can
/// show the discount before the code is given to provisioning, rather than
/// finding out once the first card opens the subscription it discounts.
///
/// When `valid` is false every other field is absent and nothing further is
/// said: an unknown code, an expired one, and one restricted to a different
/// customer are deliberately indistinguishable, so this operation cannot be
/// used to discover which codes exist.
final class PromotionCodePreview {
  /// Creates a `PromotionCodePreview` from the properties it is given.
  const PromotionCodePreview({
    required this.valid,
    this.label,
    this.percent_off,
    this.amount_off,
    this.currency,
    this.duration,
    this.duration_in_months,
    this.covers_through,
  });

  /// Whether the code can be applied by this organization. False for a code
  /// that is unknown, inactive, expired, or restricted to someone else, and the
  /// four are not told apart. It judges the code alone: a code discounts an
  /// organization's first Data API subscription only, so one that has already
  /// held a subscription is refused every code by
  /// `postOrganizationBillingProvision`, whatever this reads.
  final core.bool valid;

  /// How to name the discount to the payer. Present only when `valid` is true.
  /// Unbounded, unlike the labels a caller authors, because the text comes back
  /// from the payment provider and this contract does not get to set its
  /// ceiling.
  final core.String? label;

  /// The discount as a percentage, so 20 is twenty percent off. Present only
  /// when `valid` is true and the discount is proportional, in which case
  /// `amount_off` is absent.
  final core.double? percent_off;

  /// The discount as a fixed sum, in the currency's minor unit. Present only
  /// when `valid` is true and the discount is a fixed sum, in which case
  /// `percent_off` is absent.
  final core.int? amount_off;

  /// The ISO 4217 code `amount_off` is denominated in. Present only alongside
  /// `amount_off`.
  final core.String? currency;

  /// How long the discount lasts: `once`, `repeating` or `forever`. Present
  /// only when `valid` is true. A word rather than a number, unlike the
  /// `duration` on a segment or a directions step, which is a count of seconds.
  /// The vocabulary is the payment provider's, so it is declared as a string
  /// rather than as an enum this contract would have to bump a tag to widen.
  final core.String? duration;

  /// How many months a `repeating` code repeats for, as the payment provider
  /// counts them from the moment the subscription opens. Present only when
  /// `valid` is true and `duration` is `repeating`. `covers_through` says which
  /// calendar months that covers.
  final core.int? duration_in_months;

  /// For a `repeating` code, the last day of usage, in UTC, it would cover if
  /// the subscription it discounts opened now, as
  /// `SubscriptionDiscount.covers_through` counts it: the part of the month the
  /// subscription opens in and the full calendar months after it, so a client
  /// can say what the code covers before the card is added. Present only when
  /// `valid` is true and `duration` is `repeating`.
  final core.String? covers_through;

  /// Reads a `PromotionCodePreview` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PromotionCodePreview fromJson(core.Object? json) {
    final map = wire.object(json);
    return PromotionCodePreview(
      valid: wire.field(map, 'valid', wire.boolean),
      label: wire.fieldOrNull(map, 'label', wire.string),
      percent_off: wire.fieldOrNull(map, 'percent_off', wire.number),
      amount_off: wire.fieldOrNull(map, 'amount_off', wire.integer),
      currency: wire.fieldOrNull(map, 'currency', wire.string),
      duration: wire.fieldOrNull(map, 'duration', wire.string),
      duration_in_months: wire.fieldOrNull(
        map,
        'duration_in_months',
        wire.integer,
      ),
      covers_through: wire.fieldOrNull(map, 'covers_through', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'valid': valid,
    'label': ?label,
    'percent_off': ?percent_off,
    'amount_off': ?amount_off,
    'currency': ?currency,
    'duration': ?duration,
    'duration_in_months': ?duration_in_months,
    'covers_through': ?covers_through,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PromotionCodePreview &&
          other.valid == valid &&
          other.label == label &&
          other.percent_off == percent_off &&
          other.amount_off == amount_off &&
          other.currency == currency &&
          other.duration == duration &&
          other.duration_in_months == duration_in_months &&
          other.covers_through == covers_through);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    valid,
    label,
    percent_off,
    amount_off,
    currency,
    duration,
    duration_in_months,
    covers_through,
  ]);
}
