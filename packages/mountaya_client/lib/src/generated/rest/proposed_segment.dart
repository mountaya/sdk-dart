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
import 'import_recommendation_reason.dart';
import 'proposed_candidate.dart';
import 'segment_mode.dart';

/// One proposed segment of an import preview: a single source sub-track
/// rendered as up to two candidates (directions and/or linestring) with a
/// server recommendation the user can accept or override. `directions` is
/// absent when the activity cannot route or routing failed; `linestring` is
/// always present.
final class ProposedSegment {
  /// Creates a `ProposedSegment` from the properties it is given.
  const ProposedSegment({
    required this.recommendation,
    required this.recommendation_reason,
    this.directions,
    required this.linestring,
    required this.name,
    required this.color,
    this.speed,
  });

  /// Mode the server suggests defaulting to. Reuses the segment mode enum
  /// rather than introducing a separate recommendation type.
  final SegmentMode recommendation;

  /// Why `linestring` is recommended over `directions`. Null when `directions`
  /// is recommended.
  final ImportRecommendationReason? recommendation_reason;

  /// Routed candidate. Absent when the activity cannot route or the route could
  /// not be computed faithfully.
  final ProposedCandidate? directions;

  /// Faithful freehand-line candidate. Always present.
  final ProposedCandidate linestring;

  /// Proposed segment name: always `Segment #<n>`, numbered from 1 in chain
  /// order, which is the name the studio gives a new segment. A source's own
  /// track names are not carried over. Sent back unchanged, it is accepted by
  /// the import confirm step.
  final core.String name;

  /// Hex color code for rendering this segment on the map. Always the empty
  /// string: a preview carries no color over from the source. The import
  /// confirm step refuses an empty `color`, so leave it out there, which gives
  /// the segment the default activity color, or send one the reviewer chose.
  final core.String color;

  /// Best-effort travel speed in km/h derived from the source file's per-point
  /// timing (moving speed, excluding dwell). At least 0.01 and at most 999.99
  /// when present, the bounds the import confirm step accepts, so it can be
  /// sent back unchanged. Null when the source carries no timestamps or they
  /// describe a speed outside those bounds, in which case the segment falls
  /// back to the activity default.
  final core.double? speed;

  /// Reads a `ProposedSegment` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ProposedSegment fromJson(core.Object? json) {
    final map = wire.object(json);
    return ProposedSegment(
      recommendation: wire.field(map, 'recommendation', SegmentMode.fromJson),
      recommendation_reason: wire.fieldOrNull(
        map,
        'recommendation_reason',
        ImportRecommendationReason.fromJson,
      ),
      directions: wire.fieldOrNull(
        map,
        'directions',
        ProposedCandidate.fromJson,
      ),
      linestring: wire.field(map, 'linestring', ProposedCandidate.fromJson),
      name: wire.field(map, 'name', wire.string),
      color: wire.field(map, 'color', wire.string),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'recommendation': recommendation,
    'recommendation_reason': recommendation_reason,
    'directions': ?directions?.toJson(),
    'linestring': linestring.toJson(),
    'name': name,
    'color': color,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ProposedSegment &&
          other.recommendation == recommendation &&
          other.recommendation_reason == recommendation_reason &&
          other.directions == directions &&
          other.linestring == linestring &&
          other.name == name &&
          other.color == color &&
          other.speed == speed);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    recommendation,
    recommendation_reason,
    directions,
    linestring,
    name,
    color,
    speed,
  ]);
}
