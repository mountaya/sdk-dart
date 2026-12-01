// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'maneuver_type.dart';

/// A single turn-by-turn direction step along a routed (directions-mode)
/// segment. from_index / to_index reference the segment geometry's coordinate
/// array, the same index basis as slope_info, surface_info, and way_type_info.
/// Steps are computed when the segment is routed and returned with it; a
/// linestring segment has none.
final class ItineraryDirectionsStep {
  /// Creates an `ItineraryDirectionsStep` from the properties it is given.
  const ItineraryDirectionsStep({
    required this.distance,
    required this.duration,
    required this.exit_number,
    required this.from_index,
    required this.name,
    required this.to_index,
    required this.type,
  });

  /// Length of this step in meters.
  final core.double distance;

  /// Estimated duration of this step in seconds.
  final core.double duration;

  /// For a roundabout maneuver, the 1-based exit to take. Null for any other
  /// maneuver.
  final core.int? exit_number;

  /// Start index in the segment coordinates array (inclusive).
  final core.int from_index;

  /// Name of the way or street for this step. May be empty or "-" when the way
  /// is unnamed.
  final core.String name;

  /// End index in the segment coordinates array (inclusive).
  final core.int to_index;

  /// The maneuver this step asks for, which is what a turn-by-turn renderer
  /// picks its icon and its phrasing from. `unknown` is a real member: a
  /// provider that returns a maneuver outside the set lands there rather than
  /// dropping the step.
  final ManeuverType type;

  /// Reads an `ItineraryDirectionsStep` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryDirectionsStep fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryDirectionsStep(
      distance: wire.field(map, 'distance', wire.number),
      duration: wire.field(map, 'duration', wire.number),
      exit_number: wire.fieldOrNull(map, 'exit_number', wire.integer),
      from_index: wire.field(map, 'from_index', wire.integer),
      name: wire.field(map, 'name', wire.string),
      to_index: wire.field(map, 'to_index', wire.integer),
      type: wire.field(map, 'type', ManeuverType.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'distance': distance,
    'duration': duration,
    'exit_number': exit_number,
    'from_index': from_index,
    'name': name,
    'to_index': to_index,
    'type': type,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryDirectionsStep &&
          other.distance == distance &&
          other.duration == duration &&
          other.exit_number == exit_number &&
          other.from_index == from_index &&
          other.name == name &&
          other.to_index == to_index &&
          other.type == type);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    distance,
    duration,
    exit_number,
    from_index,
    name,
    to_index,
    type,
  ]);
}
