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

/// Aggregate counts for an itinerary.
final class ItineraryCount {
  /// Creates an `ItineraryCount` from the properties it is given.
  const ItineraryCount({
    required this.groups,
    required this.segments,
    required this.waypoints,
  });

  /// Total number of segment groups defined on the itinerary.
  final core.int groups;

  /// Total number of segments in the itinerary.
  final core.int segments;

  /// Total number of waypoints in the itinerary.
  final core.int waypoints;

  /// Reads an `ItineraryCount` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryCount fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryCount(
      groups: wire.field(map, 'groups', wire.integer),
      segments: wire.field(map, 'segments', wire.integer),
      waypoints: wire.field(map, 'waypoints', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'groups': groups,
    'segments': segments,
    'waypoints': waypoints,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryCount &&
          other.groups == groups &&
          other.segments == segments &&
          other.waypoints == waypoints);

  @core.override
  core.int get hashCode => core.Object.hashAll([groups, segments, waypoints]);
}
