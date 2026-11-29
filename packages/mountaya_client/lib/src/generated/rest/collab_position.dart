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

/// A geographic cursor position, in decimal degrees (WGS84). Null when the
/// collaborator's cursor has left the canvas.
final class CollabPosition {
  /// Creates a `CollabPosition` from the properties it is given.
  const CollabPosition({required this.lng, required this.lat});

  /// Longitude in decimal degrees, east of the prime meridian for a positive
  /// value. Bounded because a value outside the range names no point on Earth,
  /// and this one is broadcast to every other collaborator in the session
  /// rather than stored, so nothing downstream will reject it later.
  final core.double lng;

  /// Latitude in decimal degrees, north of the equator for a positive value.
  /// Bounded for the reason `lng` is, and to the narrower range: a cursor
  /// cannot be past a pole.
  final core.double lat;

  /// Reads a `CollabPosition` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabPosition fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabPosition(
      lng: wire.field(map, 'lng', wire.number),
      lat: wire.field(map, 'lat', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'lng': lng, 'lat': lat};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabPosition && other.lng == lng && other.lat == lat);

  @core.override
  core.int get hashCode => core.Object.hashAll([lng, lat]);
}
