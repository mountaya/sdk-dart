// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Parameters for updating a segment group. Only provided fields are updated;
/// omitting segment_ids leaves the group's membership untouched.
final class SegmentGroupUpdateParams {
  /// Creates a `SegmentGroupUpdateParams` from the properties it is given.
  ///
  /// `speed` is a setter, assigned in a cascade after the type is built.
  SegmentGroupUpdateParams({this.color, this.name, this.segment_ids});

  /// Hex color code used to paint the whole run as one band. Both the
  /// three-digit and the six-digit forms are accepted, in either case, and
  /// either is stored as six lowercase digits (`#F60` and `#FF6600` both as
  /// `#ff6600`), which is the form every read returns. Optional and not
  /// nullable: omit it to keep the current color. A group always has one, so
  /// there is nothing for `null` to clear.
  final core.String? color;

  /// Display name of the segment group, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Optional and not nullable: omit it to keep the current
  /// name. A name is one line: a tab, a line break or a line separator between
  /// two of its characters is a `400`, and one at either end is trimmed with
  /// the whitespace there.
  final core.String? name;

  /// The group's new membership, replacing the current one. Optional and not
  /// nullable: omit it to leave the membership untouched. Same rules as on
  /// creation: the segments must form a contiguous run of the itinerary's
  /// chain, none may already belong to another group, and at least two are
  /// required. Segments dropped from the array are un-grouped; to dissolve the
  /// group entirely, delete it instead. The upper bound is the one every
  /// identifier array on this surface carries, and a repeated identifier is
  /// refused rather than collapsed, for the reason creation gives.
  final core.List<core.String>? segment_ids;

  /// Travel speed in km/h applied to the whole run when computing the displayed
  /// duration. At least 0.01 and at most 999.99, and stored rounded to two
  /// decimal places. Omit it to keep the current override; `null` removes it,
  /// and each member segment falls back to its own speed.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.double? get speed => _speed?.value;

  /// Assigns `speed`, `null` included, which is then sent.
  set speed(core.double? value) => _speed = wire.Assigned<core.double?>(value);

  wire.Assigned<core.double?>? _speed;

  /// Reads a `SegmentGroupUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static SegmentGroupUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = SegmentGroupUpdateParams(
      color: wire.fieldOrNull(map, 'color', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      segment_ids: wire.fieldOrNull(
        map,
        'segment_ids',
        wire.listOf(wire.string),
      ),
    );
    if (map.containsKey('speed')) {
      result.speed = wire.fieldOrNull(map, 'speed', wire.number);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'color': ?color,
    'name': ?name,
    'segment_ids': ?segment_ids,
    if (_speed case final assigned?) 'speed': assigned.value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentGroupUpdateParams &&
          other.color == color &&
          other.name == name &&
          wire.same(other.segment_ids, segment_ids) &&
          other._speed == _speed);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([color, name, wire.hashOf(segment_ids), _speed]);
}
