// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity_slug.dart';

/// Input for analyzing surface and way type of an existing geometry.
final class AnalyzeGeometryInput {
  /// Creates an `AnalyzeGeometryInput` from the properties it is given.
  const AnalyzeGeometryInput({
    required this.activity,
    required this.coordinates,
    this.speed,
  });

  /// Activity to use for analysis.
  final ActivitySlug activity;

  /// Ordered list of [longitude, latitude] coordinate pairs forming the
  /// geometry (WGS 84). Between 2 and 10,000 positions; a count outside that
  /// range is VALIDATION_FAILED at ["input", "coordinates"]. The line, measured
  /// along its positions, is at most 500 km long; a longer one is
  /// VALIDATION_FAILED at ["input", "coordinates"], decided before any
  /// elevation or routing work. Each is exactly two numbers, a longitude
  /// between -180 and 180 and a latitude between -90 and 90, and one that is
  /// not is VALIDATION_FAILED at ["input", "coordinates", i]. Example:
  /// [[6.8667, 45.9195], [6.8712, 45.9231], [6.8790, 45.9160]] (a short trail
  /// segment).
  final core.List<core.List<core.double>> coordinates;

  /// Travel speed in km/h on LEVEL ground, a finite number greater than 0
  /// (anything else, NaN and Infinity included, is VALIDATION_FAILED at
  /// ["input", "speed"], never answered at the activity default), replacing the
  /// activity's default as the pace `duration` is anchored to. Omitted uses the
  /// activity default. Each stretch's resolved speed is capped at the
  /// activity's maximum speed (see SpeedInfo).
  ///
  /// It is the same field, meaning the same thing, that `directions` and
  /// `suggestions` take, which is the point of it being here. A drawn line
  /// previewed at the pace it will be saved at and the segment it becomes
  /// report the same duration; without it, analyzing a line could only ever
  /// answer at the activity default while the saved segment answered at the
  /// user's speed. Example: 4.5 for hiking, 25.0 for road cycling.
  final core.double? speed;

  /// Reads an `AnalyzeGeometryInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AnalyzeGeometryInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return AnalyzeGeometryInput(
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      coordinates: wire.field(
        map,
        'coordinates',
        wire.listOf(wire.listOf(wire.number)),
      ),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity': activity,
    'coordinates': coordinates,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AnalyzeGeometryInput &&
          other.activity == activity &&
          wire.same(other.coordinates, coordinates) &&
          other.speed == speed);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([activity, wire.hashOf(coordinates), speed]);
}
