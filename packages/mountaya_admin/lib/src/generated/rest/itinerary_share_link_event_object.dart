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

/// An itinerary's share link as a webhook event carries it: the itinerary it
/// opens and when its token was minted. The token itself is never carried:
/// `getItineraryShareLink` reads it.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ItineraryShareLinkEventObject implements WebhookEventObject {
  /// Creates an `ItineraryShareLinkEventObject` from the properties it is
  /// given.
  const ItineraryShareLinkEventObject({
    required this.itinerary_id,
    required this.created_at,
  });

  /// The kind of object this is, always `itinerary.share_link`: the family of
  /// the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `itinerary.share_link`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'itinerary.share_link';

  /// Identifier of the itinerary the link opens.
  final core.String itinerary_id;

  /// When the link's token was minted: when the link was created, or last
  /// rotated.
  final core.DateTime created_at;

  /// Reads an `ItineraryShareLinkEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryShareLinkEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryShareLinkEventObject(
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'itinerary_id': itinerary_id,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryShareLinkEventObject &&
          other.itinerary_id == itinerary_id &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([itinerary_id, created_at]);
}
