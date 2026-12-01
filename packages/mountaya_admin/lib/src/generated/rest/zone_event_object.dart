// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/rest/zone_level.dart';
import 'package:mountaya_client/src/generated/rest/zone_mode.dart';
import 'package:mountaya_client/src/generated/rest/zone_status.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A zone as a webhook event carries it: its identifiers, its name and
/// description, its level, mode and validity window, its status, whether it is
/// private, and its version. Its geometry and source are never carried:
/// `getZone` reads them.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ZoneEventObject implements WebhookEventObject {
  /// Creates a `ZoneEventObject` from the properties it is given.
  const ZoneEventObject({
    required this.id,
    required this.organization_id,
    required this.name,
    required this.description,
    required this.level,
    required this.mode,
    required this.status,
    required this.is_private,
    required this.start_at,
    required this.end_at,
    required this.version,
    required this.created_by,
    required this.created_at,
    required this.updated_at,
  });

  /// The kind of object this is, always `zone`: the family of the event types
  /// that carry it, and what tells the members of `WebhookEventObject` apart.
  ///
  /// It is always `zone`, the value naming this member of its union, which the
  /// type writes itself.
  core.String get object => 'zone';

  /// Identifier of the zone.
  final core.String id;

  /// Identifier of the organization the zone belongs to.
  final core.String organization_id;

  /// The zone's name.
  final core.String name;

  /// The zone's description, null when it has none.
  final core.String? description;

  /// The zone's severity level.
  final ZoneLevel level;

  /// How the zone's area was drawn.
  final ZoneMode mode;

  /// Whether the zone has a live publication once this change was made.
  final ZoneStatus status;

  /// Whether the zone is private to the organization.
  final core.bool is_private;

  /// When the zone's validity window opens, null when it has always been in
  /// force.
  final core.DateTime? start_at;

  /// When the zone's validity window closes, null when it never lapses.
  final core.DateTime? end_at;

  /// The zone's version once this change was made. It climbs with every change
  /// a read of the zone shows, so of two events about one zone the one carrying
  /// the higher `version` is the later state: events are not delivered in
  /// order. A delete is the zone's last version change: `zone.deleted` carries
  /// the version one past the last the zone held, so an event about it that
  /// arrives after its delete is never the later state.
  final core.int version;

  /// The user who created the zone.
  final RelationToUser created_by;

  /// When the zone was created.
  final core.DateTime created_at;

  /// When the zone last changed.
  final core.DateTime updated_at;

  /// Reads a `ZoneEventObject` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZoneEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      level: wire.field(map, 'level', ZoneLevel.fromJson),
      mode: wire.field(map, 'mode', ZoneMode.fromJson),
      status: wire.field(map, 'status', ZoneStatus.fromJson),
      is_private: wire.field(map, 'is_private', wire.boolean),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
      end_at: wire.fieldOrNull(map, 'end_at', wire.dateTime),
      version: wire.field(map, 'version', wire.integer),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'name': name,
    'description': description,
    'level': level,
    'mode': mode,
    'status': status,
    'is_private': is_private,
    'start_at': wire.orNull(start_at, wire.writeDateTime),
    'end_at': wire.orNull(end_at, wire.writeDateTime),
    'version': version,
    'created_by': created_by.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.name == name &&
          other.description == description &&
          other.level == level &&
          other.mode == mode &&
          other.status == status &&
          other.is_private == is_private &&
          other.start_at == start_at &&
          other.end_at == end_at &&
          other.version == version &&
          other.created_by == created_by &&
          other.created_at == created_at &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    name,
    description,
    level,
    mode,
    status,
    is_private,
    start_at,
    end_at,
    version,
    created_by,
    created_at,
    updated_at,
  ]);
}
