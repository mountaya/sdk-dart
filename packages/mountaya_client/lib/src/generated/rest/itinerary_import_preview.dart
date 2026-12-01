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
import 'import_warning.dart';
import 'proposed_segment.dart';
import 'proposed_waypoint.dart';

/// Non-persisted result of an itinerary import preview: the proposed itinerary
/// draft a user reviews before confirming. Carries the proposed segments (each
/// with its candidate modes and recommendation), the parsed waypoints, the
/// best-effort name and activity, and any non-fatal warnings. No itinerary,
/// segment, or waypoint is written.
final class ItineraryImportPreview {
  /// Creates an `ItineraryImportPreview` from the properties it is given.
  const ItineraryImportPreview({
    required this.name,
    this.description,
    required this.activity_id,
    required this.segments,
    required this.waypoints,
    required this.warnings,
  });

  /// Best-effort itinerary name parsed from the source.
  ///
  /// Unbounded here, unlike every other name in this contract, and for the
  /// reason ItineraryImportPreview.description gives: the value is copied out
  /// of an uploaded file and is not validated until the draft is confirmed.
  /// POST /v1/itineraries/import applies the ceiling, so editing this into
  /// range is part of reviewing the draft rather than something the preview
  /// already did.
  final core.String name;

  /// Best-effort itinerary description parsed from the source. Absent when the
  /// source carries none.
  ///
  /// Unbounded here, unlike every other description in this contract. The value
  /// is copied out of an uploaded file and is not validated until the draft is
  /// confirmed, so a source carrying more than 100 characters produces a
  /// preview carrying them too. POST /v1/itineraries/import applies the
  /// 100-character ceiling, which is why editing this down is part of reviewing
  /// the draft rather than something the preview already did.
  final core.String? description;

  /// Activity resolved for the import: the request's `activity_id`, which an
  /// upload always carries.
  final core.String activity_id;

  /// The proposed segments, in the order they would be chained. Nothing is
  /// persisted until `postItineraryImport` confirms them.
  final core.List<ProposedSegment> segments;

  /// The proposed waypoints that belong to the itinerary rather than to any one
  /// segment, in the order the source gives them.
  ///
  /// At most 5,000, the most `postItineraryImport` persists in one request, so
  /// the draft confirms as it stands: a source carrying more proposes its first
  /// 5,000 and reports `waypoints-truncated` in `warnings`.
  final core.List<ProposedWaypoint> waypoints;

  /// File-level observations reported without refusing the file, one entry per
  /// occurrence. Empty when there is nothing to report.
  final core.List<ImportWarning> warnings;

  /// Reads an `ItineraryImportPreview` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryImportPreview fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryImportPreview(
      name: wire.field(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      activity_id: wire.field(map, 'activity_id', wire.string),
      segments: wire.field(
        map,
        'segments',
        wire.listOf(ProposedSegment.fromJson),
      ),
      waypoints: wire.field(
        map,
        'waypoints',
        wire.listOf(ProposedWaypoint.fromJson),
      ),
      warnings: wire.field(
        map,
        'warnings',
        wire.listOf(ImportWarning.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'description': ?description,
    'activity_id': activity_id,
    'segments': [for (final e0 in segments) e0.toJson()],
    'waypoints': [for (final e0 in waypoints) e0.toJson()],
    'warnings': warnings,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryImportPreview &&
          other.name == name &&
          other.description == description &&
          other.activity_id == activity_id &&
          wire.same(other.segments, segments) &&
          wire.same(other.waypoints, waypoints) &&
          wire.same(other.warnings, warnings));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    name,
    description,
    activity_id,
    wire.hashOf(segments),
    wire.hashOf(waypoints),
    wire.hashOf(warnings),
  ]);
}
