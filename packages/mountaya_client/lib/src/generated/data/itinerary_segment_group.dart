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

/// A named, colored grouping over a contiguous run of an itinerary's segments,
/// so several physically-separate segments read as one logical leg ("Day 1",
/// "Stage 3").
///
/// A group is presentation only. Its members are unchanged by grouping: each
/// keeps its own geometry, metrics, and position. The group overrides only the
/// name, color, and (when set) the speed shown for that run. Membership is
/// carried on each member segment's `groupId` rather than nested here.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ItinerarySegmentGroup {
  /// Creates an `ItinerarySegmentGroup` from the properties it is given.
  const ItinerarySegmentGroup({this.id, this.name, this.color, this.speed});

  /// Group identifier.
  final core.String? id;

  /// Display name of the group. Example: "Day 1".
  final core.String? name;

  /// Hex color code used to paint the whole run as one band. Always set,
  /// because a group with no color would be indistinguishable from no group at
  /// all.
  final core.String? color;

  /// Travel speed in km/h applied to the whole run when computing the displayed
  /// duration; null means no override, so each member keeps its own speed and
  /// the run's duration is the sum of its members'.
  final core.double? speed;

  /// Reads an `ItinerarySegmentGroup` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItinerarySegmentGroup fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegmentGroup(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      color: wire.fieldOrNull(map, 'color', wire.string),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'color': ?color,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegmentGroup &&
          other.id == id &&
          other.name == name &&
          other.color == color &&
          other.speed == speed);

  @core.override
  core.int get hashCode => core.Object.hashAll([id, name, color, speed]);
}
