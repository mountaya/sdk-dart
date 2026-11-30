// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// An itinerary's place in a collection: which collection, which itinerary, and
/// where it sits. `getCollection` reads the order of the whole.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class CollectionItineraryEventObject implements WebhookEventObject {
  /// Creates a `CollectionItineraryEventObject` from the properties it is
  /// given.
  const CollectionItineraryEventObject({
    required this.collection_id,
    required this.itinerary_id,
    this.position,
    required this.collection_version,
  });

  /// The kind of object this is, always `collection.itinerary`: the family of
  /// the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `collection.itinerary`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'collection.itinerary';

  /// Identifier of the collection.
  final core.String collection_id;

  /// Identifier of the itinerary.
  final core.String itinerary_id;

  /// Where the itinerary sits in the collection once this change was made,
  /// counted from
  /// 0. Absent on `collection.itinerary.removed`. A move shifts the itineraries
  ///    between its two positions, which record no event of their own.
  final core.int? position;

  /// The collection's `version` once this change was made, which every change
  /// to what it holds moves. Of two events about one collection, the one
  /// carrying the higher figure is the later state.
  final core.int collection_version;

  /// Reads a `CollectionItineraryEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionItineraryEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionItineraryEventObject(
      collection_id: wire.field(map, 'collection_id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      position: wire.fieldOrNull(map, 'position', wire.integer),
      collection_version: wire.field(map, 'collection_version', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'collection_id': collection_id,
    'itinerary_id': itinerary_id,
    'position': ?position,
    'collection_version': collection_version,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionItineraryEventObject &&
          other.collection_id == collection_id &&
          other.itinerary_id == itinerary_id &&
          other.position == position &&
          other.collection_version == collection_version);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    collection_id,
    itinerary_id,
    position,
    collection_version,
  ]);
}
