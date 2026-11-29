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

/// Parameters for duplicating an itinerary into the key's organization,
/// optionally keeping only part of its content. Omitting both `segment_ids` and
/// `waypoint_ids` copies the itinerary whole, however many segments and
/// waypoints it holds; the lists are for a partial copy. Either way a source
/// holding more than 500,000 positions is not copied: `postItineraryDuplicate`
/// refuses it with a `413`.
///
/// Duplication is a pure copy: the selected segments keep their stored geometry
/// and metrics verbatim and are never re-routed, so the copy is byte-identical
/// to what the source shows. The copy is always private, never carries the
/// source's share link, and starts unpublished.
final class ItineraryDuplicateParams {
  /// Creates an `ItineraryDuplicateParams` from the properties it is given.
  const ItineraryDuplicateParams({
    required this.name,
    this.organization_id,
    this.segment_ids,
    this.waypoint_ids,
  });

  /// Display name of the new itinerary, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Refused with a `409` when another itinerary in the
  /// organization already carries it. A name is one line: a tab, a line break
  /// or a line separator between two of its characters is a `400`, and one at
  /// either end is trimmed with the whitespace there.
  final core.String name;

  /// Identifier of the organization that will own the copy. It must be the
  /// key's organization; omitted, it is that organization, whichever
  /// organization the source itinerary belongs to.
  final core.String? organization_id;

  /// Identifiers of the source segments to copy, for a partial copy. Optional
  /// and not nullable: omit it to copy every segment of the source's chain,
  /// however many it holds, read from the source as the `surface` parameter
  /// describes, so a whole copy of a published snapshot never names ids that
  /// change at every publish.
  ///
  /// Sent, the ids must form a contiguous run of the source's chain, which is
  /// what keeps the copy a connected route: trimming from either end is
  /// allowed, dropping an interior segment is not. At least one is required, so
  /// an empty list is a `400` naming `segment_ids`.
  ///
  /// The ids are those of the source as it is read, which the `surface`
  /// parameter describes: a published snapshot's segments carry their own ids,
  /// which change at every publish. An id that is not a segment of the source
  /// as read is a `400` naming its position in the array, not a `404`.
  ///
  /// A source group is carried over only when at least two of its members are
  /// kept.
  ///
  /// At most 1,000, the ceiling the import confirm puts on the segments of one
  /// request: a list names work bought with one request, so it is bounded,
  /// while omitting it copies the chain whole whatever its length. Over it is a
  /// validation error, never a truncation.
  ///
  /// A repeated identifier is refused rather than collapsed, because a repeat
  /// would make the run read as shorter than it is and let a selection that is
  /// not contiguous pass the span check.
  final core.List<core.String>? segment_ids;

  /// Identifiers of the source waypoints to copy, for a partial copy. Waypoints
  /// are standalone markers, so any subset is valid, and an empty list copies
  /// none. Optional and not nullable: omit it to copy every waypoint of the
  /// source as read, however many it holds. At most 5,000, the ceiling the
  /// import confirm puts on the waypoints of one request. As with
  /// `segment_ids`, an id that is not a waypoint of the source as read is a
  /// `400` naming its position in the array, and a repeated identifier is a
  /// `400` naming the repeat, as it is for `segment_ids`.
  final core.List<core.String>? waypoint_ids;

  /// Reads an `ItineraryDuplicateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryDuplicateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryDuplicateParams(
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      segment_ids: wire.fieldOrNull(
        map,
        'segment_ids',
        wire.listOf(wire.string),
      ),
      waypoint_ids: wire.fieldOrNull(
        map,
        'waypoint_ids',
        wire.listOf(wire.string),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'organization_id': ?organization_id,
    'segment_ids': ?segment_ids,
    'waypoint_ids': ?waypoint_ids,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryDuplicateParams &&
          other.name == name &&
          other.organization_id == organization_id &&
          wire.same(other.segment_ids, segment_ids) &&
          wire.same(other.waypoint_ids, waypoint_ids));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    name,
    organization_id,
    wire.hashOf(segment_ids),
    wire.hashOf(waypoint_ids),
  ]);
}
