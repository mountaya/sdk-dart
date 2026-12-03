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

import 'webhook_event_object.dart';

/// A collection's share link as a webhook event carries it: the collection it
/// opens and when its token was minted. The token itself is never carried:
/// `getCollectionShareLink` reads it.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class CollectionShareLinkEventObject implements WebhookEventObject {
  /// Creates a `CollectionShareLinkEventObject` from the properties it is
  /// given.
  const CollectionShareLinkEventObject({
    required this.collection_id,
    required this.created_at,
  });

  /// The kind of object this is, always `collection.share_link`: the family of
  /// the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `collection.share_link`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'collection.share_link';

  /// Identifier of the collection the link opens.
  final core.String collection_id;

  /// When the link's token was minted: when the link was created, or last
  /// rotated.
  final core.DateTime created_at;

  /// Reads a `CollectionShareLinkEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionShareLinkEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionShareLinkEventObject(
      collection_id: wire.field(map, 'collection_id', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'collection_id': collection_id,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionShareLinkEventObject &&
          other.collection_id == collection_id &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([collection_id, created_at]);
}
