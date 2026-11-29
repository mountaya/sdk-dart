// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'relation_to_user.dart';

/// A named, colored grouping over a contiguous run of an itinerary's segments,
/// so several physically-separate segments read as one logical leg ("Day 1",
/// "Stage 3") on the elevation profile and in the segment chooser.
///
/// A group is presentation only. Its members are unchanged by grouping: each
/// keeps its own geometry, metrics, revision history, and position, and each
/// stays individually selectable and editable. The group overrides only the
/// name, color, and (when set) the speed shown for that run. Membership is
/// carried on each member segment's group_id rather than nested here, because
/// the ordered segment chain stays the itinerary's primary structure.
final class ItinerarySegmentGroup {
  /// Creates an `ItinerarySegmentGroup` from the properties it is given.
  const ItinerarySegmentGroup({
    required this.color,
    required this.created_at,
    required this.created_by,
    required this.id,
    required this.itinerary_id,
    required this.name,
    required this.revision,
    required this.speed,
  });

  /// Hex color code used to paint the whole run as one band. Always the
  /// six-digit lowercase form, whichever form was written. Always set, because
  /// a group with no color would be indistinguishable from no group at all.
  final core.String color;

  /// Timestamp of the segment group's creation.
  final core.DateTime created_at;

  /// The user who created the segment group. It is the author rather than the
  /// last editor, and it does not move when another member edits the segment
  /// group.
  final RelationToUser created_by;

  /// Unique identifier of the group.
  final core.String id;

  /// Identifier of the parent itinerary.
  final core.String itinerary_id;

  /// Display name of the segment group.
  final core.String name;

  /// Revision number of the segment group, incremented on each change. No
  /// request takes it.
  final core.int revision;

  /// Travel speed in km/h applied to the whole run when computing the displayed
  /// duration, stored rounded to two decimal places and at most 999.99. Null
  /// means no override: each member segment keeps using its own speed (or the
  /// default activity speed where it has none), and the run's duration is the
  /// sum of its members'.
  final core.double? speed;

  /// Reads an `ItinerarySegmentGroup` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItinerarySegmentGroup fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegmentGroup(
      color: wire.field(map, 'color', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      revision: wire.field(map, 'revision', wire.integer),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'color': color,
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'id': id,
    'itinerary_id': itinerary_id,
    'name': name,
    'revision': revision,
    'speed': speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegmentGroup &&
          other.color == color &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.name == name &&
          other.revision == revision &&
          other.speed == speed);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    color,
    created_at,
    created_by,
    id,
    itinerary_id,
    name,
    revision,
    speed,
  ]);
}
