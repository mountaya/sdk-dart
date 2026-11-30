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
import 'itinerary_count.dart';
import 'itinerary_segment.dart';
import 'itinerary_segment_group.dart';
import 'itinerary_status.dart';
import 'itinerary_waypoint.dart';
import 'relation_to_user.dart';

/// An itinerary with its full list of segments, waypoints, and segment groups
/// included, plus its derived publication state.
final class ItineraryWithDetails {
  /// Creates an `ItineraryWithDetails` from the properties it is given.
  const ItineraryWithDetails({
    required this.activity_id,
    required this.ascent,
    required this.count,
    required this.created_at,
    required this.created_by,
    required this.description,
    required this.distance,
    required this.id,
    required this.is_private,
    required this.is_verified,
    required this.name,
    required this.organization_id,
    required this.etag,
    required this.revision,
    required this.status,
    required this.updated_at,
    required this.groups,
    required this.has_unpublished_changes,
    required this.published_at,
    required this.segments,
    required this.waypoints,
  });

  /// Identifier of the activity type for the whole itinerary. Set at creation
  /// and immutable; every segment shares this activity.
  final core.String activity_id;

  /// Total elevation gain across all of the itinerary's segments, in meters
  /// (the sum of each segment's ascent). Matches the unit of
  /// ItinerarySegment.ascent. Null when no segment contributes an ascent value
  /// (e.g. the itinerary has no segments, or none carry elevation data).
  final core.int? ascent;

  /// How many segments and waypoints the itinerary holds. A summary count, so a
  /// client can size a list without fetching the details.
  final ItineraryCount count;

  /// Timestamp of the itinerary's creation.
  final core.DateTime created_at;

  /// The user who created the itinerary. It is the author rather than the last
  /// editor, and it does not move when another member edits the itinerary.
  final RelationToUser created_by;

  /// Free-text description of the itinerary. Null when it has none.
  final core.String? description;

  /// Total distance across all of the itinerary's segments, in meters (the sum
  /// of each segment's distance). Matches the unit and measurement basis of
  /// ItinerarySegment.distance, so segments routed through waypoints and drawn
  /// freehand sum to a single comparable quantity. Null when no segment
  /// contributes a distance value (e.g. the itinerary has no segments, or none
  /// have been computed).
  final core.double? distance;

  /// Unique identifier of the itinerary.
  final core.String id;

  /// Whether the itinerary is private. A private itinerary is reached only with
  /// the key of the organization that owns it, so a private personal itinerary,
  /// owned by no organization, is reached by no key. A public itinerary is
  /// readable by id, read-only, by any publishable key, as last published, and
  /// it is listed only in its own organization's listings. A share token
  /// reaches only what its link names, the itinerary or a collection holding
  /// it, and reaches it whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization. Privacy is read from the
  /// draft, so a change takes effect at once rather than at the next publish.
  final core.bool is_private;

  /// Whether the itinerary has been verified by the organization.
  final core.bool is_verified;

  /// Display name of the itinerary.
  final core.String name;

  /// Identifier of the organization that owns this itinerary. Null for a
  /// personal itinerary, made from an individual account and owned by no
  /// organization.
  final core.String? organization_id;

  /// The version of everything a read of this itinerary returns, the one the
  /// `ETag` of that read carries, opaque and compared whole. Unlike `revision`,
  /// it moves on every write that changes the read: the itinerary's own fields,
  /// a segment, segment group or waypoint, a merge, split or convert, and a
  /// publish or unpublish, so a client holding it knows whether anything it
  /// shows is stale. A share link minted or revoked leaves it where it is. A
  /// draft read and a read served the published snapshot carry different tags.
  /// Send it as `If-Match` to make a write to the itinerary conditional.
  final core.String etag;

  /// Revision number of the itinerary's own fields: 1 at creation, and raised
  /// by every accepted `patchItinerary`, even one that changes nothing. Edits
  /// to its segments, waypoints and groups leave it where it is, since each of
  /// those carries a `revision` of its own. On a read served the published
  /// snapshot it is the publication number instead. A consumer holding an older
  /// copy compares it with the `revision` a change frame carries; no request
  /// takes it.
  final core.int revision;

  /// Whether the itinerary is published right now, that is whether it has a
  /// live publication. Derived server-side; read-only and never accepted as an
  /// input. Taking an itinerary down returns it to `draft`, although its
  /// publication number is kept, so a later publish takes the next one. Note
  /// this is independent of is_private: a draft is invisible on the public
  /// surfaces however public its privacy setting says it is.
  ///
  /// It sits on the itinerary rather than on the detailed read because it is a
  /// fact about the resource rather than about the publication serving it. A
  /// listing is where a client decides whether to offer withdrawal, and one
  /// that had to fetch each itinerary in full to find that out would be making
  /// a request per itinerary to render a menu. The other two derived fields
  /// (published_at and has_unpublished_changes) describe the publication
  /// relative to the draft and stay with the detailed read, which is the one
  /// that serves it.
  final ItineraryStatus status;

  /// Timestamp of the itinerary's last change, counting changes to its
  /// segments, segment groups and waypoints, a deletion among them. Always
  /// present: it equals `created_at` until the itinerary is first changed.
  final core.DateTime updated_at;

  /// Segment groups defined on this itinerary. Flat, not nested inside the
  /// segments: the ordered segment chain stays the primary structure, and each
  /// segment points back at its group through its group_id. Empty when the
  /// itinerary has no groups.
  final core.List<ItinerarySegmentGroup> groups;

  /// Whether the draft has been edited since the last publish, so the public
  /// surfaces are serving something older than what the studio shows. Derived
  /// server-side by comparing the itinerary's updated_at against its latest
  /// publication; read-only and never accepted as an input. Every write to the
  /// itinerary, its segments, its segment groups and its waypoints moves
  /// updated_at, a deletion among them, so each of those edits sets it. Always
  /// false while status is draft. status itself is on Itinerary, so a listing
  /// answers "is this live" without this read.
  ///
  /// The server writes it, and a request never sends it.
  final core.bool has_unpublished_changes;

  /// Timestamp of the itinerary's live publication, or null when it has none:
  /// when it has never been published, or has been taken down. Derived
  /// server-side: publishing is the only thing that sets it, taking the
  /// itinerary down clears it, and it is never accepted as an input.
  ///
  /// The server writes it, and a request never sends it.
  final core.DateTime? published_at;

  /// Ordered list of segments belonging to this itinerary.
  final core.List<ItinerarySegment> segments;

  /// Ordered list of waypoints belonging to this itinerary.
  final core.List<ItineraryWaypoint> waypoints;

  /// Reads an `ItineraryWithDetails` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryWithDetails fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryWithDetails(
      activity_id: wire.field(map, 'activity_id', wire.string),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      count: wire.field(map, 'count', ItineraryCount.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      description: wire.fieldOrNull(map, 'description', wire.string),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      id: wire.field(map, 'id', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      is_verified: wire.field(map, 'is_verified', wire.boolean),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      etag: wire.field(map, 'etag', wire.string),
      revision: wire.field(map, 'revision', wire.integer),
      status: wire.field(map, 'status', ItineraryStatus.fromJson),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
      groups: wire.field(
        map,
        'groups',
        wire.listOf(ItinerarySegmentGroup.fromJson),
      ),
      has_unpublished_changes: wire.field(
        map,
        'has_unpublished_changes',
        wire.boolean,
      ),
      published_at: wire.fieldOrNull(map, 'published_at', wire.dateTime),
      segments: wire.field(
        map,
        'segments',
        wire.listOf(ItinerarySegment.fromJson),
      ),
      waypoints: wire.field(
        map,
        'waypoints',
        wire.listOf(ItineraryWaypoint.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity_id': activity_id,
    'ascent': ascent,
    'count': count.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'description': description,
    'distance': distance,
    'id': id,
    'is_private': is_private,
    'is_verified': is_verified,
    'name': name,
    'organization_id': organization_id,
    'etag': etag,
    'revision': revision,
    'status': status,
    'updated_at': wire.writeDateTime(updated_at),
    'groups': [for (final e0 in groups) e0.toJson()],
    'has_unpublished_changes': has_unpublished_changes,
    'published_at': wire.orNull(published_at, wire.writeDateTime),
    'segments': [for (final e0 in segments) e0.toJson()],
    'waypoints': [for (final e0 in waypoints) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryWithDetails &&
          other.activity_id == activity_id &&
          other.ascent == ascent &&
          other.count == count &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.description == description &&
          other.distance == distance &&
          other.id == id &&
          other.is_private == is_private &&
          other.is_verified == is_verified &&
          other.name == name &&
          other.organization_id == organization_id &&
          other.etag == etag &&
          other.revision == revision &&
          other.status == status &&
          other.updated_at == updated_at &&
          wire.same(other.groups, groups) &&
          other.has_unpublished_changes == has_unpublished_changes &&
          other.published_at == published_at &&
          wire.same(other.segments, segments) &&
          wire.same(other.waypoints, waypoints));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity_id,
    ascent,
    count,
    created_at,
    created_by,
    description,
    distance,
    id,
    is_private,
    is_verified,
    name,
    organization_id,
    etag,
    revision,
    status,
    updated_at,
    wire.hashOf(groups),
    has_unpublished_changes,
    published_at,
    wire.hashOf(segments),
    wire.hashOf(waypoints),
  ]);
}
