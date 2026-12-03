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

/// Routing capabilities and parameters for an activity. Carries the feature
/// flags indicating which capabilities are available, along with routing
/// parameters such as the default travel speed.
final class ActivityCapabilities {
  /// Creates an `ActivityCapabilities` from the properties it is given.
  const ActivityCapabilities({
    required this.analysis,
    required this.default_speed,
    required this.directions,
    required this.linestring,
  });

  /// Whether surface and way type analysis is available for this activity.
  final core.bool analysis;

  /// Default travel speed in km/h used to seed a segment's speed for this
  /// activity.
  final core.double default_speed;

  /// Whether turn-by-turn routing via the directions engine is available.
  final core.bool directions;

  /// Whether freehand line editing is available for this activity.
  final core.bool linestring;

  /// Reads an `ActivityCapabilities` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ActivityCapabilities fromJson(core.Object? json) {
    final map = wire.object(json);
    return ActivityCapabilities(
      analysis: wire.field(map, 'analysis', wire.boolean),
      default_speed: wire.field(map, 'default_speed', wire.number),
      directions: wire.field(map, 'directions', wire.boolean),
      linestring: wire.field(map, 'linestring', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'analysis': analysis,
    'default_speed': default_speed,
    'directions': directions,
    'linestring': linestring,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ActivityCapabilities &&
          other.analysis == analysis &&
          other.default_speed == default_speed &&
          other.directions == directions &&
          other.linestring == linestring);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([analysis, default_speed, directions, linestring]);
}
