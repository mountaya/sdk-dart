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

/// The former value of each field a `collection.updated` event's change moved,
/// as its `data.previous_attributes` carries them, each typed as
/// `CollectionEventObject` types it.
final class CollectionUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const CollectionUpdatedPreviousAttributes({
    this.name,
    this.description,
    this.is_private,
    this.moved = const {},
  });

  /// The collection's name.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? name;

  /// The collection's description, null when it has none.
  ///
  /// The value it held before the change: `null` where it held `null` and where
  /// the change did not move it, which [moved] tells apart.
  final core.String? description;

  /// Whether the collection is private to the organization.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.bool? is_private;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static CollectionUpdatedPreviousAttributes fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionUpdatedPreviousAttributes(
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      is_private: wire.fieldOrNull(map, 'is_private', wire.boolean),
      moved: wire.keysOf(map, ['name', 'description', 'is_private']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('name')) 'name': name,
    if (moved.contains('description')) 'description': description,
    if (moved.contains('is_private')) 'is_private': is_private,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionUpdatedPreviousAttributes &&
          other.name == name &&
          other.description == description &&
          other.is_private == is_private &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([name, description, is_private, wire.hashOf(moved)]);
}
