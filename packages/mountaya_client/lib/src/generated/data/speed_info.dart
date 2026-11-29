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

/// A coordinate index range with an associated travel speed in km/h.
///
/// This is the RESOLVED speed the travel-time model computed for that stretch
/// from the flat pace and the ground it crosses, not the flat pace itself.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SpeedInfo {
  /// Creates a `SpeedInfo` from the properties it is given.
  const SpeedInfo({this.fromIndex, this.toIndex, this.value});

  /// Start index in the coordinates array (inclusive).
  final core.int? fromIndex;

  /// End index in the coordinates array (inclusive).
  final core.int? toIndex;

  /// Travel speed in km/h over this stretch. Always positive. Slower than the
  /// flat pace on a climb, faster on a descent, and reduced further by a coarse
  /// surface or a technical trail. Never above the activity's maximum speed, in
  /// km/h: 12 for HIKING_AND_TRAIL, 20 for PROFESSIONAL_TRAIL, 22 for RUNNING,
  /// 60 for ROAD_CYCLING, 40 for BACKCOUNTRY_SKIING and SKI_TOURING, 30 for
  /// CROSS_COUNTRY_SKIING and 8 for SNOWSHOE_WALKING. A stretch at that cap
  /// stays there whatever `speed` asks for.
  final core.double? value;

  /// Reads a `SpeedInfo` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static SpeedInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return SpeedInfo(
      fromIndex: wire.fieldOrNull(map, 'fromIndex', wire.integer),
      toIndex: wire.fieldOrNull(map, 'toIndex', wire.integer),
      value: wire.fieldOrNull(map, 'value', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'fromIndex': ?fromIndex,
    'toIndex': ?toIndex,
    'value': ?value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SpeedInfo &&
          other.fromIndex == fromIndex &&
          other.toIndex == toIndex &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([fromIndex, toIndex, value]);
}
