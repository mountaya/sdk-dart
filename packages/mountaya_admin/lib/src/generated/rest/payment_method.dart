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

import 'payment_method_card.dart';
import 'payment_method_sepa_debit.dart';

/// A payment method saved against the organization's billing account. `type`
/// says which instrument it is and which sub-object is present: `card` carries
/// `card`, and `sepa_debit` carries `sepa_debit`. `is_default` marks the one
/// invoices and subscriptions charge; at most one saved method carries it, and
/// none does until a default has been chosen.
final class PaymentMethod {
  /// Creates a `PaymentMethod` from the properties it is given.
  const PaymentMethod({
    required this.id,
    required this.type,
    required this.is_default,
    this.card,
    this.sepa_debit,
  });

  /// Identifier of the payment method. It is what names the method when making
  /// it the default or detaching it. Opaque, and issued by the payment provider
  /// rather than by Mountaya, so do not parse it as a UUID the way every `id`
  /// Mountaya issues can be. It is the same `pm_` identifier the
  /// `payment_method_id` path parameter takes.
  final core.String id;

  /// Which instrument the method is, in the payment provider's own words, and
  /// so an open set rather than an enum: `card` and `sepa_debit` are the two
  /// that carry a sub-object below. A method of any other kind is listed too,
  /// with neither sub-object, so a client that can only show those two reads
  /// this to skip the rest rather than failing on it.
  final core.String type;

  /// Whether this is the method invoices and subscriptions charge.
  final core.bool is_default;

  /// The card's display details. Present only when `type` is `card`.
  final PaymentMethodCard? card;

  /// The mandate's display details. Present only when `type` is `sepa_debit`.
  final PaymentMethodSepaDebit? sepa_debit;

  /// Reads a `PaymentMethod` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static PaymentMethod fromJson(core.Object? json) {
    final map = wire.object(json);
    return PaymentMethod(
      id: wire.field(map, 'id', wire.string),
      type: wire.field(map, 'type', wire.string),
      is_default: wire.field(map, 'is_default', wire.boolean),
      card: wire.fieldOrNull(map, 'card', PaymentMethodCard.fromJson),
      sepa_debit: wire.fieldOrNull(
        map,
        'sepa_debit',
        PaymentMethodSepaDebit.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'type': type,
    'is_default': is_default,
    'card': ?card?.toJson(),
    'sepa_debit': ?sepa_debit?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PaymentMethod &&
          other.id == id &&
          other.type == type &&
          other.is_default == is_default &&
          other.card == card &&
          other.sepa_debit == sepa_debit);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([id, type, is_default, card, sepa_debit]);
}
