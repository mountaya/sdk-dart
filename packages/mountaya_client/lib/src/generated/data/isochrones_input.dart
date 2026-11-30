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
import 'activity_slug.dart';
import 'range_type.dart';

/// Input for computing isochrones.
final class IsochronesInput {
  /// Creates an `IsochronesInput` from the properties it is given.
  const IsochronesInput({
    required this.activity,
    required this.locations,
    required this.range,
    required this.rangeType,
    this.speed,
  });

  /// Activity to use for routing. BACKCOUNTRY_SKIING has no routing, and
  /// GRAVEL_BIKE and MOUNTAIN_BIKE are unavailable: all three are
  /// VALIDATION_FAILED at ["input", "activity"].
  final ActivitySlug activity;

  /// Starting locations as [longitude, latitude] coordinate pairs (WGS 84), one
  /// or two (none, or more than two, is VALIDATION_FAILED at ["input",
  /// "locations"]). Each is exactly two numbers, a longitude between -180 and
  /// 180 and a latitude between -90 and 90, and one that is not is
  /// VALIDATION_FAILED at ["input", "locations", i]. Each location is placed on
  /// the activity's network as a `directions` waypoint is, within the same
  /// radius (400 meters for most activities) and on the ways the activity
  /// routes on, so a way it avoids, a ferry line for one, never places it. A
  /// location no such way lies near is VALIDATION_FAILED at ["input",
  /// "locations", i], one entry per such location: a point in a lake or out at
  /// sea, for example. Example: [[6.8712, 45.9231]] (single origin at
  /// Chamonix).
  final core.List<core.List<core.double>> locations;

  /// Range values in seconds (TIME) or meters (DISTANCE), one to six (none, or
  /// more than six, is VALIDATION_FAILED at ["input", "range"]). Each is
  /// greater than zero and at most 7,200 seconds or 25,000 meters, and one that
  /// is not is VALIDATION_FAILED at ["input", "range", i]. Multiple values
  /// produce concentric isochrones. Example: [600, 1200, 1800] for 10, 20, 30
  /// minute isochrones (TIME). Example: [5000, 10000] for 5 km and 10 km
  /// isochrones (DISTANCE).
  final core.List<core.double> range;

  /// Whether the range is expressed in time or distance.
  ///
  /// A TIME budget is measured with the routing engine's own travel-time model,
  /// not the terrain-aware model behind `duration` on `directions`,
  /// `suggestions` and `analyzeGeometry`, so an isochrone's edge and a route's
  /// duration are not interchangeable figures.
  final RangeType rangeType;

  /// Travel speed in km/h, a finite number greater than 0 (anything else, NaN
  /// and Infinity included, is VALIDATION_FAILED at ["input", "speed"]). When
  /// provided, the time budget is stretched by the ratio of this pace to the
  /// routing engine's own pace for the activity, 5 km/h for the activities on
  /// foot and on skis and 20 km/h for ROAD_CYCLING, so the polygon covers the
  /// ground this pace reaches within the requested range. The stretched budget
  /// is held to the same 7,200 seconds as a range: a speed that takes any range
  /// value past it, once multiplied by that ratio, is VALIDATION_FAILED at
  /// ["input", "speed"]. At 10 km/h on foot, for example, every range value
  /// must be at most 3,600 seconds. Only meaningful when rangeType is TIME: a
  /// distance range is speed-independent, and pairing the two is
  /// VALIDATION_FAILED at ["input", "speed"].
  final core.double? speed;

  /// Reads an `IsochronesInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static IsochronesInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return IsochronesInput(
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      locations: wire.field(
        map,
        'locations',
        wire.listOf(wire.listOf(wire.number)),
      ),
      range: wire.field(map, 'range', wire.listOf(wire.number)),
      rangeType: wire.field(map, 'rangeType', RangeType.fromJson),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity': activity,
    'locations': locations,
    'range': range,
    'rangeType': rangeType,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is IsochronesInput &&
          other.activity == activity &&
          wire.same(other.locations, locations) &&
          wire.same(other.range, range) &&
          other.rangeType == rangeType &&
          other.speed == speed);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity,
    wire.hashOf(locations),
    wire.hashOf(range),
    rangeType,
    speed,
  ]);
}
