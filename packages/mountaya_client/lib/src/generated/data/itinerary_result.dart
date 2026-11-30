// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity_slug.dart';
import 'itinerary_segment.dart';
import 'itinerary_segment_group.dart';
import 'itinerary_waypoint.dart';

/// A single itinerary with its segments and waypoints.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ItineraryResult {
  /// Creates an `ItineraryResult` from the properties it is given.
  const ItineraryResult({
    this.id,
    this.name,
    this.description,
    this.activitySlug,
    this.distance,
    this.ascent,
    this.isPrivate,
    this.organizationId,
    this.segments,
    this.waypoints,
    this.groups,
    this.segmentCount,
    this.waypointCount,
    this.groupCount,
  });

  /// Itinerary identifier.
  final core.String? id;

  /// Display name of the itinerary.
  final core.String? name;

  /// Free-text description of the itinerary. Null when it has none.
  final core.String? description;

  /// Itinerary activity slug; null when no activity is assigned.
  final ActivitySlug? activitySlug;

  /// Total distance across all of the itinerary's segments, in meters; null
  /// when no segment contributes a distance value (for example the itinerary
  /// has no segments, or none have been computed).
  final core.double? distance;

  /// Total elevation gain across all of the itinerary's segments, in meters;
  /// null when no segment contributes an ascent value.
  final core.int? ascent;

  /// Whether the itinerary is private. A private itinerary is served only to a
  /// key of the organization that owns it; no other organization's key reaches
  /// it, even with its id. A public one ('anyone with the link') is also served
  /// by id to any other organization's key, as last published, but is never
  /// listed in another organization's search results.
  final core.bool? isPrivate;

  /// Identifier of the organization that owns this itinerary. Null for a
  /// personal itinerary, made from an individual account and owned by no
  /// organization.
  final core.String? organizationId;

  /// Segments in itinerary order.
  final core.List<ItinerarySegment>? segments;

  /// Waypoints in itinerary order.
  final core.List<ItineraryWaypoint>? waypoints;

  /// Segment groups defined on this itinerary, in no guaranteed order: key them
  /// by `id` rather than by position. Flat rather than nested inside the
  /// segments: the ordered segment chain stays the itinerary's primary
  /// structure, and each segment points back at its group through `groupId`.
  /// Empty when the itinerary has no groups.
  final core.List<ItinerarySegmentGroup>? groups;

  /// Number of segments on the itinerary. Always equals the length of
  /// `segments`.
  final core.int? segmentCount;

  /// Number of waypoints on the itinerary. Always equals the length of
  /// `waypoints`.
  final core.int? waypointCount;

  /// Number of segment groups on the itinerary. Always equals the length of
  /// `groups`.
  final core.int? groupCount;

  /// Reads an `ItineraryResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryResult(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      activitySlug: wire.fieldOrNull(
        map,
        'activitySlug',
        ActivitySlug.fromJson,
      ),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      isPrivate: wire.fieldOrNull(map, 'isPrivate', wire.boolean),
      organizationId: wire.fieldOrNull(map, 'organizationId', wire.string),
      segments: wire.fieldOrNull(
        map,
        'segments',
        wire.listOf(ItinerarySegment.fromJson),
      ),
      waypoints: wire.fieldOrNull(
        map,
        'waypoints',
        wire.listOf(ItineraryWaypoint.fromJson),
      ),
      groups: wire.fieldOrNull(
        map,
        'groups',
        wire.listOf(ItinerarySegmentGroup.fromJson),
      ),
      segmentCount: wire.fieldOrNull(map, 'segmentCount', wire.integer),
      waypointCount: wire.fieldOrNull(map, 'waypointCount', wire.integer),
      groupCount: wire.fieldOrNull(map, 'groupCount', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'description': ?description,
    'activitySlug': ?activitySlug,
    'distance': ?distance,
    'ascent': ?ascent,
    'isPrivate': ?isPrivate,
    'organizationId': ?organizationId,
    'segments': ?wire.orNull(
      segments,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'waypoints': ?wire.orNull(
      waypoints,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'groups': ?wire.orNull(groups, (v0) => [for (final e0 in v0) e0.toJson()]),
    'segmentCount': ?segmentCount,
    'waypointCount': ?waypointCount,
    'groupCount': ?groupCount,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryResult &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.activitySlug == activitySlug &&
          other.distance == distance &&
          other.ascent == ascent &&
          other.isPrivate == isPrivate &&
          other.organizationId == organizationId &&
          wire.same(other.segments, segments) &&
          wire.same(other.waypoints, waypoints) &&
          wire.same(other.groups, groups) &&
          other.segmentCount == segmentCount &&
          other.waypointCount == waypointCount &&
          other.groupCount == groupCount);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    name,
    description,
    activitySlug,
    distance,
    ascent,
    isPrivate,
    organizationId,
    wire.hashOf(segments),
    wire.hashOf(waypoints),
    wire.hashOf(groups),
    segmentCount,
    waypointCount,
    groupCount,
  ]);
}
