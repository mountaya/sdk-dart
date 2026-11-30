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

/// The optional overlay behaviours one side of the wire supports. `timestamp`
/// means that side resolves the moment the overlay depicts: server-side by
/// serving the tile for a requested instant, client-side by restyling data it
/// already holds. False on both sides means the overlay has no time dimension.
final class OverlaySupportedCapabilities {
  /// Creates an `OverlaySupportedCapabilities` from the properties it is given.
  const OverlaySupportedCapabilities({required this.timestamp});

  /// Whether this side of the wire resolves the moment the overlay depicts.
  final core.bool timestamp;

  /// Reads an `OverlaySupportedCapabilities` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OverlaySupportedCapabilities fromJson(core.Object? json) {
    final map = wire.object(json);
    return OverlaySupportedCapabilities(
      timestamp: wire.field(map, 'timestamp', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'timestamp': timestamp};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OverlaySupportedCapabilities && other.timestamp == timestamp);

  @core.override
  core.int get hashCode => core.Object.hashAll([timestamp]);
}
