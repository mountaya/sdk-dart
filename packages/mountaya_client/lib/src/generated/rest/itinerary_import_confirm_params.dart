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
import 'itinerary_import_confirm_segment.dart';
import 'itinerary_import_confirm_waypoint.dart';

/// Parameters for confirming (persisting) a reviewed itinerary import draft.
/// The whole draft is persisted atomically: the itinerary name, privacy, and
/// activity, the ordered finalized segments, and the finalized waypoints. Every
/// segment's metrics are recomputed server-side from its defining geometry and
/// are never accepted as inputs.
final class ItineraryImportConfirmParams {
  /// Creates an `ItineraryImportConfirmParams` from the properties it is given.
  const ItineraryImportConfirmParams({
    required this.name,
    this.description,
    required this.is_private,
    required this.activity_id,
    this.organization_id,
    required this.segments,
    required this.waypoints,
  });

  /// Display name of the new itinerary, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Refused with a `409` when another itinerary in the
  /// organization already carries it. A name is one line: a tab, a line break
  /// or a line separator between two of its characters is a `400`, and one at
  /// either end is trimmed with the whitespace there.
  final core.String name;

  /// Free-text description of the itinerary, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit it, or send one that trims to nothing, to create the itinerary
  /// without one.
  final core.String? description;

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

  /// Identifier of the activity type for the itinerary, one `getActivities`
  /// lists; any other identifier is a `400`.
  final core.String activity_id;

  /// Identifier of the organization that will own the imported itinerary. It
  /// must be the key's organization; omitted, it is that organization.
  final core.String? organization_id;

  /// Ordered finalized segments to persist.
  ///
  /// At most 1,000, a bound on the size of one request rather than on what an
  /// itinerary may hold: a preview proposes at most 60 segments, and a draft
  /// edited past 1,000 is a `400` naming `segments`.
  final core.List<ItineraryImportConfirmSegment> segments;

  /// The waypoints to persist, as reviewed. Sending an empty array persists no
  /// waypoints, which is not the same as omitting the field.
  ///
  /// At most 5,000, a bound on the size of one request rather than on what an
  /// itinerary may hold: a preview proposes at most 5,000 waypoints, and a
  /// draft edited past 5,000 is a `400` naming `waypoints`.
  final core.List<ItineraryImportConfirmWaypoint> waypoints;

  /// Reads an `ItineraryImportConfirmParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryImportConfirmParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryImportConfirmParams(
      name: wire.field(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      activity_id: wire.field(map, 'activity_id', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      segments: wire.field(
        map,
        'segments',
        wire.listOf(ItineraryImportConfirmSegment.fromJson),
      ),
      waypoints: wire.field(
        map,
        'waypoints',
        wire.listOf(ItineraryImportConfirmWaypoint.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'description': ?description,
    'is_private': is_private,
    'activity_id': activity_id,
    'organization_id': ?organization_id,
    'segments': [for (final e0 in segments) e0.toJson()],
    'waypoints': [for (final e0 in waypoints) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryImportConfirmParams &&
          other.name == name &&
          other.description == description &&
          other.is_private == is_private &&
          other.activity_id == activity_id &&
          other.organization_id == organization_id &&
          wire.same(other.segments, segments) &&
          wire.same(other.waypoints, waypoints));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    name,
    description,
    is_private,
    activity_id,
    organization_id,
    wire.hashOf(segments),
    wire.hashOf(waypoints),
  ]);
}
