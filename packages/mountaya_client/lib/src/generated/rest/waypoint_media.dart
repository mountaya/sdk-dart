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
import 'waypoint_link.dart';
import 'waypoint_photo.dart';

/// Photos and external links attached to a waypoint. Media is referenced by URL
/// rather than uploaded: Mountaya stores the address, never the bytes. Null
/// when the waypoint carries no media.
final class WaypointMedia {
  /// Creates a `WaypointMedia` from the properties it is given.
  ///
  /// `links` and `photos` are setters, assigned in a cascade after the type is
  /// built.
  WaypointMedia();

  /// Labelled external links, in the order they should be shown. Null when none
  /// are attached. Never an empty array. At most 10: the server enforces the
  /// ceiling, and a list over it is a validation error rather than a
  /// truncation.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.List<WaypointLink>? get links => _links?.value;

  /// Assigns `links`, `null` included, which is then sent.
  set links(core.List<WaypointLink>? value) =>
      _links = wire.Assigned<core.List<WaypointLink>?>(value);

  wire.Assigned<core.List<WaypointLink>?>? _links;

  /// Photographs of the place, in the order they should be shown. Null when
  /// none are attached. Never an empty array. At most 10: the server enforces
  /// the ceiling, and a list over it is a validation error rather than a
  /// truncation.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.List<WaypointPhoto>? get photos => _photos?.value;

  /// Assigns `photos`, `null` included, which is then sent.
  set photos(core.List<WaypointPhoto>? value) =>
      _photos = wire.Assigned<core.List<WaypointPhoto>?>(value);

  wire.Assigned<core.List<WaypointPhoto>?>? _photos;

  /// Reads a `WaypointMedia` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointMedia fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointMedia();
    if (map.containsKey('links')) {
      result.links = wire.fieldOrNull(
        map,
        'links',
        wire.listOf(WaypointLink.fromJson),
      );
    }
    if (map.containsKey('photos')) {
      result.photos = wire.fieldOrNull(
        map,
        'photos',
        wire.listOf(WaypointPhoto.fromJson),
      );
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_links case final assigned?)
      'links': wire.orNull(
        assigned.value,
        (v0) => [for (final e0 in v0) e0.toJson()],
      ),
    if (_photos case final assigned?)
      'photos': wire.orNull(
        assigned.value,
        (v0) => [for (final e0 in v0) e0.toJson()],
      ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointMedia &&
          other._links == _links &&
          other._photos == _photos);

  @core.override
  core.int get hashCode => core.Object.hashAll([_links, _photos]);
}
