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

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;
import 'waypoint_icon.dart';
import 'waypoint_mode.dart';

/// One standalone waypoint carried through an import preview unchanged from the
/// parsed source. The user may edit or drop it before confirming.
final class ProposedWaypoint {
  /// Creates a `ProposedWaypoint` from the properties it is given.
  const ProposedWaypoint({
    required this.mode,
    required this.geojson,
    this.name,
    this.description,
    this.icon,
  });

  /// Waypoint mode: poi when the source carried a mappable icon, otherwise
  /// point.
  final WaypointMode mode;

  /// GeoJSON Point representing the waypoint location.
  final rfc7946.GeoJsonGeometry geojson;

  /// Proposed waypoint name, 2 to 30 characters: the name the file carried,
  /// trimmed and shortened to 30 characters. A `poi` always carries one, a
  /// default drawn from its icon when the file named nothing, since a `poi`
  /// requires a name; a `point` the file named nothing for omits it. Sent back
  /// unchanged, it is accepted by the import confirm step.
  final core.String? name;

  /// Best-effort waypoint description. Omitted when the source carried none.
  ///
  /// Unbounded here, unlike every other description in this contract, and for
  /// the reason ItineraryImportPreview.description gives: the value is copied
  /// out of an uploaded file and is not validated until the draft is confirmed.
  /// POST /v1/itineraries/import applies the ceiling, so editing this into
  /// range is part of reviewing the draft rather than something the preview
  /// already did.
  final core.String? description;

  /// Best-effort waypoint icon. Omitted when the source symbol could not be
  /// mapped.
  final WaypointIcon? icon;

  /// Reads a `ProposedWaypoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ProposedWaypoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return ProposedWaypoint(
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
      (other is ProposedWaypoint &&
          other.mode == mode &&
          other.geojson == geojson &&
          other.name == name &&
          other.description == description &&
          other.icon == icon);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([mode, geojson, name, description, icon]);
}
