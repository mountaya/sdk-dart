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

/// The former value of each field a `collection.itinerary.moved` event's change
/// moved, as its `data.previous_attributes` carries them, each typed as
/// `CollectionItineraryEventObject` types it.
final class CollectionItineraryMovedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const CollectionItineraryMovedPreviousAttributes({
    this.position,
    this.moved = const {},
  });

  /// Where the itinerary sits in the collection once this change was made,
  /// counted from
  /// 0. Absent on `collection.itinerary.removed`. A move shifts the itineraries
  ///    between its two positions, which record no event of their own.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.int? position;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static CollectionItineraryMovedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return CollectionItineraryMovedPreviousAttributes(
      position: wire.fieldOrNull(map, 'position', wire.integer),
      moved: wire.keysOf(map, ['position']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('position')) 'position': position,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionItineraryMovedPreviousAttributes &&
          other.position == position &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([position, wire.hashOf(moved)]);
}
