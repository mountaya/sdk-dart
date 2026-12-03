// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'speed_info.dart';

/// One segment of an itinerary, re-timed at a requested flat pace. The segment
/// is identified by its own `id`, so a client joins this entry to the segment
/// it already holds rather than trusting array position across two calls.
///
/// `duration` and `speed_info` come out of the same walk over the same
/// geometry, so the total and the per-stretch speeds can never disagree:
/// summing each stretch's length divided by its `value` reproduces `duration`,
/// exactly as it does on `ItinerarySegment`.
final class ItineraryPaceSegment {
  /// Creates an `ItineraryPaceSegment` from the properties it is given.
  const ItineraryPaceSegment({
    required this.duration,
    required this.id,
    required this.speed_info,
  });

  /// Travel duration of the segment in seconds at the requested pace. Always
  /// present: turning a pace into a duration is this operation's whole job. A
  /// segment with no geometry, or none the model can walk, answers `0` rather
  /// than null, and contributes nothing to the itinerary total.
  final core.double duration;

  /// Identifier of the segment this entry times. It is the stored segment's own
  /// id, unchanged: the re-time computes a duration, it does not create
  /// anything. On a re-time of the published snapshot it is the snapshot's id,
  /// which differs from the draft's and changes at every publish, so join it to
  /// a `getItinerary` read served the same version.
  final core.String id;

  /// Resolved travel speed in km/h along the segment geometry at the requested
  /// pace. Each entry references a coordinate index range, the same index basis
  /// the stored segment's `speed_info` uses. Empty for a segment with no
  /// geometry, which is the same case `duration: 0` describes.
  ///
  /// This is the per-stretch speed the duration was integrated over, not the
  /// requested pace: the model still slows a climb, speeds a descent, and
  /// charges for a coarse surface or a technical trail. Only the flat pace it
  /// starts from changed.
  ///
  /// Never null, where the segment's own `speed_info` is. That one is nullable
  /// because the metric may never have been computed for the segment; a re-time
  /// always ran, so "it ran and found no geometry to walk" is a different
  /// answer from "nobody has asked yet" and the two are spelled apart rather
  /// than collapsed onto one absent value.
  final core.List<SpeedInfo> speed_info;

  /// Reads an `ItineraryPaceSegment` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryPaceSegment fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryPaceSegment(
      duration: wire.field(map, 'duration', wire.number),
      id: wire.field(map, 'id', wire.string),
      speed_info: wire.field(
        map,
        'speed_info',
        wire.listOf(SpeedInfo.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'duration': duration,
    'id': id,
    'speed_info': [for (final e0 in speed_info) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryPaceSegment &&
          other.duration == duration &&
          other.id == id &&
          wire.same(other.speed_info, speed_info));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([duration, id, wire.hashOf(speed_info)]);
}
