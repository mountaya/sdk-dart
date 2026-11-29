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

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The former value of each field a `zone.updated` event's change moved, as its
/// `data.previous_attributes` carries them, each typed as `ZoneEventObject`
/// types it.
final class ZoneUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const ZoneUpdatedPreviousAttributes({
    this.name,
    this.description,
    this.level,
    this.mode,
    this.is_private,
    this.start_at,
    this.end_at,
    this.moved = const {},
  });

  /// The zone's name.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? name;

  /// The zone's description, null when it has none.
  ///
  /// The value it held before the change: `null` where it held `null` and where
  /// the change did not move it, which [moved] tells apart.
  final core.String? description;

  /// The zone's severity level.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final rest_schema.ZoneLevel? level;

  /// How the zone's area was drawn.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final rest_schema.ZoneMode? mode;

  /// Whether the zone is private to the organization.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.bool? is_private;

  /// When the zone's validity window opens, null when it has always been in
  /// force.
  ///
  /// The value it held before the change: `null` where it held `null` and where
  /// the change did not move it, which [moved] tells apart.
  final core.DateTime? start_at;

  /// When the zone's validity window closes, null when it never lapses.
  ///
  /// The value it held before the change: `null` where it held `null` and where
  /// the change did not move it, which [moved] tells apart.
  final core.DateTime? end_at;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static ZoneUpdatedPreviousAttributes fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneUpdatedPreviousAttributes(
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      level: wire.fieldOrNull(map, 'level', rest_schema.ZoneLevel.fromJson),
      mode: wire.fieldOrNull(map, 'mode', rest_schema.ZoneMode.fromJson),
      is_private: wire.fieldOrNull(map, 'is_private', wire.boolean),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
      end_at: wire.fieldOrNull(map, 'end_at', wire.dateTime),
      moved: wire.keysOf(map, [
        'name',
        'description',
        'level',
        'mode',
        'is_private',
        'start_at',
        'end_at',
      ]),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('name')) 'name': name,
    if (moved.contains('description')) 'description': description,
    if (moved.contains('level')) 'level': level,
    if (moved.contains('mode')) 'mode': mode,
    if (moved.contains('is_private')) 'is_private': is_private,
    if (moved.contains('start_at'))
      'start_at': wire.orNull(start_at, wire.writeDateTime),
    if (moved.contains('end_at'))
      'end_at': wire.orNull(end_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneUpdatedPreviousAttributes &&
          other.name == name &&
          other.description == description &&
          other.level == level &&
          other.mode == mode &&
          other.is_private == is_private &&
          other.start_at == start_at &&
          other.end_at == end_at &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    name,
    description,
    level,
    mode,
    is_private,
    start_at,
    end_at,
    wire.hashOf(moved),
  ]);
}
