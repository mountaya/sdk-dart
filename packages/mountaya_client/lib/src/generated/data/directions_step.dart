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

/// A single turn-by-turn direction step referencing a coordinate index range on
/// the route geometry (same index basis as SurfaceInfo/WayTypeInfo/SlopeInfo).
/// Shared leaf type for both DirectionsRoute and SuggestionRoute.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class DirectionsStep {
  /// Creates a `DirectionsStep` from the properties it is given.
  const DirectionsStep({
    this.fromIndex,
    this.toIndex,
    this.type,
    this.name,
    this.distance,
    this.duration,
    this.exitNumber,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int? fromIndex;

  /// End index in the route coordinates array (inclusive).
  final core.int? toIndex;

  /// Maneuver to perform at the start of this step.
  final ManeuverType? type;

  /// Name of the way/street for this step. May be empty or "-" when unnamed.
  final core.String? name;

  /// Length of this step in meters: the routing engine's figure for the step,
  /// rescaled by the factor that takes the engine's own route length to the
  /// route's measured `distance`.
  final core.double? distance;

  /// Estimated duration of this step in seconds, from the same travel-time
  /// model as the route's `duration`, over the step's stretch of the geometry.
  final core.double? duration;

  /// For a roundabout maneuver, the 1-based exit to take. Null for any other
  /// maneuver, matching `exit_number` on the REST resource, which is nullable
  /// for the same reason.
  final core.int? exitNumber;

  /// Reads a `DirectionsStep` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static DirectionsStep fromJson(core.Object? json) {
    final map = wire.object(json);
    return DirectionsStep(
      fromIndex: wire.fieldOrNull(map, 'fromIndex', wire.integer),
      toIndex: wire.fieldOrNull(map, 'toIndex', wire.integer),
      type: wire.fieldOrNull(map, 'type', ManeuverType.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      exitNumber: wire.fieldOrNull(map, 'exitNumber', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'fromIndex': ?fromIndex,
    'toIndex': ?toIndex,
    'type': ?type,
    'name': ?name,
    'distance': ?distance,
    'duration': ?duration,
    'exitNumber': ?exitNumber,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is DirectionsStep &&
          other.fromIndex == fromIndex &&
          other.toIndex == toIndex &&
          other.type == type &&
          other.name == name &&
          other.distance == distance &&
          other.duration == duration &&
          other.exitNumber == exitNumber);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    fromIndex,
    toIndex,
    type,
    name,
    distance,
    duration,
    exitNumber,
  ]);
}
