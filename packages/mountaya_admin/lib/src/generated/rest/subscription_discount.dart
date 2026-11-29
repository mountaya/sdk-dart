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

/// The discount on a subscription. It is read from the subscription itself
/// rather than remembered from the moment the code was given, so a client shows
/// the active discount on every visit and not only on the one where the code
/// was entered. It says how long the discount lasts and, when it stops, when,
/// so a client never presents a discount that is about to lapse as a lasting
/// one. A subscription carrying more than one discount answers the code given
/// at signup when it carries one, else the first. Absent from a subscription
/// carrying no discount, and from one whose `ends_at` has passed, since no
/// later invoice carries it.
final class SubscriptionDiscount {
  /// Creates a `SubscriptionDiscount` from the properties it is given.
  const SubscriptionDiscount({
    required this.duration,
    required this.ends_at,
    required this.covers_through,
    required this.label,
    this.percent_off,
    this.amount_off,
    this.currency,
  });

  /// How long the discount lasts: `once`, `repeating` or `forever`, the same
  /// vocabulary the promotion-code preview answers, so a client describes the
  /// running discount the way it described the code. A word rather than a
  /// number, unlike the `duration` on a segment or a directions step, which is
  /// a count of seconds. The vocabulary is the payment provider's, so it is
  /// declared as a string rather than as an enum this contract would have to
  /// bump a tag to widen.
  final core.String duration;

  /// When the discount stops applying, for a `repeating` discount: the start of
  /// the day after `covers_through`, at 00:00 UTC, when the invoice for its
  /// last month is issued; invoices issued after it carry no discount. Null for
  /// a `forever` discount, which never ends, and for a `once` discount, which
  /// applies to a single invoice and has no date of its own.
  final core.DateTime? ends_at;

  /// The last day of usage, in UTC, that the discount covers, for a `repeating`
  /// discount: the last day of the last calendar month it discounts, every
  /// invoice for a later month being charged in full. A discount repeating for
  /// two months or more covers the part of the month the subscription opened in
  /// and as many full calendar months as it repeats, less one, the month it
  /// opened in counting as the first of them when it opened on the 1st; one
  /// repeating for a single month covers the month the subscription opened in.
  /// So a code repeating for two months on a subscription opened on 15 November
  /// covers its usage through 31 December, and opened on 1 December, through 31
  /// December too. A discount that did not start with the subscription, one
  /// added to it later, covers the months the payment provider discounts:
  /// through the day before the latest 1st, at 00:00 UTC, that comes strictly
  /// before the provider ends it. Null for a `once` or `forever` discount.
  final core.String? covers_through;

  /// How to name the discount to the payer, never empty: the discount's own
  /// name, else the promotion code it was applied with, else, for an unnamed
  /// discount applied without a code, the discount's identifier at the payment
  /// provider.
  final core.String label;

  /// The discount as a percentage, so 20 is twenty percent off. Present only
  /// when the discount is proportional, in which case `amount_off` is absent.
  final core.double? percent_off;

  /// The discount as a fixed sum, in the currency's minor unit. Present only
  /// when the discount is a fixed sum, in which case `percent_off` is absent.
  final core.int? amount_off;

  /// The ISO 4217 code `amount_off` is denominated in. Present only alongside
  /// `amount_off`.
  final core.String? currency;

  /// Reads a `SubscriptionDiscount` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static SubscriptionDiscount fromJson(core.Object? json) {
    final map = wire.object(json);
    return SubscriptionDiscount(
      duration: wire.field(map, 'duration', wire.string),
      ends_at: wire.fieldOrNull(map, 'ends_at', wire.dateTime),
      covers_through: wire.fieldOrNull(map, 'covers_through', wire.string),
      label: wire.field(map, 'label', wire.string),
      percent_off: wire.fieldOrNull(map, 'percent_off', wire.number),
      amount_off: wire.fieldOrNull(map, 'amount_off', wire.integer),
      currency: wire.fieldOrNull(map, 'currency', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'duration': duration,
    'ends_at': wire.orNull(ends_at, wire.writeDateTime),
    'covers_through': covers_through,
    'label': label,
    'percent_off': ?percent_off,
    'amount_off': ?amount_off,
    'currency': ?currency,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SubscriptionDiscount &&
          other.duration == duration &&
          other.ends_at == ends_at &&
          other.covers_through == covers_through &&
          other.label == label &&
          other.percent_off == percent_off &&
          other.amount_off == amount_off &&
          other.currency == currency);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    duration,
    ends_at,
    covers_through,
    label,
    percent_off,
    amount_off,
    currency,
  ]);
}
