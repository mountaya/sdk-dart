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

/// Timing published for a waypoint: the instant a participant must have left it
/// by, and how long they are expected to spend there. Null when the waypoint
/// carries no timing.
///
/// A cut-off is an absolute instant and nothing else: one spelling of the rule,
/// so no reader has to decide between two.
final class WaypointTiming {
  /// Creates a `WaypointTiming` from the properties it is given.
  ///
  /// `cutoff_at` and `stop_duration` are setters, assigned in a cascade after
  /// the type is built.
  WaypointTiming();

  /// Absolute wall-clock instant by which this waypoint must be left. Null when
  /// the waypoint has no cut-off.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.DateTime? get cutoff_at => _cutoff_at?.value;

  /// Assigns `cutoff_at`, `null` included, which is then sent.
  set cutoff_at(core.DateTime? value) =>
      _cutoff_at = wire.Assigned<core.DateTime?>(value);

  wire.Assigned<core.DateTime?>? _cutoff_at;

  /// Time expected to be spent at this waypoint, in seconds: a hut stop, an aid
  /// station or a scheduled break, at most thirty days. Null when no stop is
  /// planned.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.int? get stop_duration => _stop_duration?.value;

  /// Assigns `stop_duration`, `null` included, which is then sent.
  set stop_duration(core.int? value) =>
      _stop_duration = wire.Assigned<core.int?>(value);

  wire.Assigned<core.int?>? _stop_duration;

  /// Reads a `WaypointTiming` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointTiming fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointTiming();
    if (map.containsKey('cutoff_at')) {
      result.cutoff_at = wire.fieldOrNull(map, 'cutoff_at', wire.dateTime);
    }
    if (map.containsKey('stop_duration')) {
      result.stop_duration = wire.fieldOrNull(
        map,
        'stop_duration',
        wire.integer,
      );
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_cutoff_at case final assigned?)
      'cutoff_at': wire.orNull(assigned.value, wire.writeDateTime),
    if (_stop_duration case final assigned?) 'stop_duration': assigned.value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointTiming &&
          other._cutoff_at == _cutoff_at &&
          other._stop_duration == _stop_duration);

  @core.override
  core.int get hashCode => core.Object.hashAll([_cutoff_at, _stop_duration]);
}
