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

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;
import 'waypoint_icon.dart';
import 'waypoint_mode.dart';

/// One finalized waypoint of a confirmed itinerary import. `mode` and `geojson`
/// are always required, and a `poi` requires `name` and `icon` as well; a
/// `point` may carry neither.
final class ItineraryImportConfirmWaypoint {
  /// Creates an `ItineraryImportConfirmWaypoint` from the properties it is
  /// given.
  const ItineraryImportConfirmWaypoint({
    required this.mode,
    required this.geojson,
    this.name,
    this.description,
    this.icon,
  });

  /// Whether the waypoint is a point of interest, which carries a name and an
  /// icon, or a standalone point marker, which may be unnamed.
  final WaypointMode mode;

  /// A bare GeoJSON Point representing the waypoint location, the shape a
  /// preview proposes it in. Any other geometry, a GeometryCollection holding a
  /// Point included, is a 400 naming that waypoint's `geojson`. A position
  /// outside the longitude and latitude ranges, or one of more than three
  /// numbers, is a 400 naming the position at fault, for example `geojson[0]`.
  final rfc7946.GeoJsonGeometry geojson;

  /// Display name of the waypoint, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Required when `mode` is `poi`; a `point` may omit it.
  /// A `poi` sent without one is a `400` naming `name`. A name is one line: a
  /// tab, a line break or a line separator between two of its characters is a
  /// `400`, and one at either end is trimmed with the whitespace there.
  final core.String? name;

  /// Free-text description of the waypoint, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit it, or send one that trims to nothing, to create the waypoint without
  /// one.
  final core.String? description;

  /// Icon to draw this waypoint with. Required for a `poi`, which sent without
  /// one is a `400` naming `icon`; optional for a `point`, which shows it when
  /// set. `flag-start` and `flag-end` are refused on every write (400). Not
  /// nullable: omit it for a `point` without one.
  final WaypointIcon? icon;

  /// Reads an `ItineraryImportConfirmWaypoint` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static ItineraryImportConfirmWaypoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryImportConfirmWaypoint(
      mode: wire.field(map, 'mode', WaypointMode.fromJson),
      geojson: wire.field(map, 'geojson', wire.geometry),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      icon: wire.fieldOrNull(map, 'icon', WaypointIcon.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'mode': mode,
    'geojson': geojson.toJson(),
    'name': ?name,
    'description': ?description,
    'icon': ?icon,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryImportConfirmWaypoint &&
          other.mode == mode &&
          other.geojson == geojson &&
          other.name == name &&
          other.description == description &&
          other.icon == icon);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([mode, geojson, name, description, icon]);
}
