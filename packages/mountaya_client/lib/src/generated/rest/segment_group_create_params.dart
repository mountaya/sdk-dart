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

/// Parameters for grouping a contiguous run of an itinerary's segments under
/// one name and color.
///
/// The segments themselves are not modified: grouping only overrides the name,
/// color, and speed shown for that run on the elevation profile and in the
/// segment chooser.
final class SegmentGroupCreateParams {
  /// Creates a `SegmentGroupCreateParams` from the properties it is given.
  const SegmentGroupCreateParams({
    required this.color,
    required this.name,
    required this.segment_ids,
    this.speed,
  });

  /// Hex color code used to paint the whole run as one band. Required, because
  /// a group with no color is indistinguishable from no group at all. Both the
  /// three-digit and the six-digit forms are accepted, in either case, and
  /// either is stored as six lowercase digits (`#F60` and `#FF6600` both as
  /// `#ff6600`), which is the form every read returns.
  final core.String color;

  /// Display name of the segment group, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// Identifiers of the segments to group. They must form a contiguous run of
  /// the itinerary's chain (their positions must be consecutive, in any order
  /// within the array) and none may already belong to another group.
  ///
  /// At least two are required: a one-segment group is indistinguishable from
  /// setting that segment's own name and color. The upper bound is the one
  /// every identifier array on this surface carries.
  ///
  /// A repeated identifier is refused rather than collapsed, because a repeat
  /// would make the run read as shorter than it is and let a selection that is
  /// not contiguous pass the span check.
  final core.List<core.String> segment_ids;

  /// Travel speed in km/h applied to the whole run when computing the displayed
  /// duration. At least 0.01 and at most 999.99, and stored rounded to two
  /// decimal places.
  ///
  /// Optional and not nullable: omit it for no override, in which case each
  /// member segment keeps using its own speed. The update operation types the
  /// same field nullable, because there `null` removes an override.
  final core.double? speed;

  /// Reads a `SegmentGroupCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static SegmentGroupCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return SegmentGroupCreateParams(
      color: wire.field(map, 'color', wire.string),
      name: wire.field(map, 'name', wire.string),
      segment_ids: wire.field(map, 'segment_ids', wire.listOf(wire.string)),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'color': color,
    'name': name,
    'segment_ids': segment_ids,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentGroupCreateParams &&
          other.color == color &&
          other.name == name &&
          wire.same(other.segment_ids, segment_ids) &&
          other.speed == speed);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([color, name, wire.hashOf(segment_ids), speed]);
}
