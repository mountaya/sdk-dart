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
import 'itinerary_pace_segment.dart';

/// An itinerary re-timed at one flat pace: the total, and every segment that
/// made it up. Nothing here is stored. The itinerary's committed speeds are
/// untouched and the next reader without a pace of their own is served the
/// author's figures.
///
/// The requested pace REPLACES every per-segment `speed` and every segment
/// group's `speed` override for the length of this answer. A group override
/// that survived would produce a run whose duration disagreed with the total
/// below, so one pace means one pace: the reader asked how long the line takes
/// at their rate, not at their rate except where the author said otherwise.
///
/// What the pace does not change is the ground. Surfaces, way types and trail
/// difficulty are properties of the line, not of who walks it, so the model
/// still slows a climb, speeds a descent and charges for a coarse surface. Only
/// the flat pace it starts from moved. That is why `speed_info` is the one
/// info-family member returned and the others are not repeated here.
///
/// Neither is `distance`, nor a segment count: neither moves with a pace, both
/// are already carried by `ItineraryWithDetails` and its segments, and a second
/// copy could only disagree with the first.
final class ItineraryPace {
  /// Creates an `ItineraryPace` from the properties it is given.
  const ItineraryPace({required this.duration, required this.segments});

  /// Total travel duration of the itinerary in seconds at the requested pace.
  /// Equal to the sum of `segments[].duration`, so a client may display either
  /// without the two disagreeing.
  final core.double duration;

  /// One entry per segment of the itinerary, in itinerary order. Every segment
  /// is present, including a segment with no geometry, which answers `0`.
  final core.List<ItineraryPaceSegment> segments;

  /// Reads an `ItineraryPace` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryPace fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryPace(
      duration: wire.field(map, 'duration', wire.number),
      segments: wire.field(
        map,
        'segments',
        wire.listOf(ItineraryPaceSegment.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'duration': duration,
    'segments': [for (final e0 in segments) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryPace &&
          other.duration == duration &&
          wire.same(other.segments, segments));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([duration, wire.hashOf(segments)]);
}
