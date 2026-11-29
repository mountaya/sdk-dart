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
import 'waypoint_link.dart';
import 'waypoint_photo.dart';

/// Photos and external links attached to a waypoint. Media is referenced by URL
/// rather than uploaded: Mountaya stores the address, never the bytes.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaypointMedia {
  /// Creates a `WaypointMedia` from the properties it is given.
  const WaypointMedia({this.photos, this.links});

  /// Photographs of the place, in display order. Null when none are attached:
  /// the empty case is carried as null rather than as an empty list.
  final core.List<WaypointPhoto>? photos;

  /// Labelled external links, in display order. Null when none are attached:
  /// the empty case is carried as null rather than as an empty list.
  final core.List<WaypointLink>? links;

  /// Reads a `WaypointMedia` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointMedia fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointMedia(
      photos: wire.fieldOrNull(
        map,
        'photos',
        wire.listOf(WaypointPhoto.fromJson),
      ),
      links: wire.fieldOrNull(map, 'links', wire.listOf(WaypointLink.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'photos': ?wire.orNull(photos, (v0) => [for (final e0 in v0) e0.toJson()]),
    'links': ?wire.orNull(links, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointMedia &&
          wire.same(other.photos, photos) &&
          wire.same(other.links, links));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(photos), wire.hashOf(links)]);
}
