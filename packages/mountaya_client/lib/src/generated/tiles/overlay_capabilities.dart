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
import 'overlay_supported_capabilities.dart';

/// Where each of an overlay's optional capabilities is handled. The two sides
/// are declared separately because they are independent: the same capability
/// can be answered in the tile, answered by the client, answered by both, or
/// answered by neither.
final class OverlayCapabilities {
  /// Creates an `OverlayCapabilities` from the properties it is given.
  const OverlayCapabilities({required this.client, required this.server});

  /// Which of the optional behaviours the CLIENT is expected to provide for
  /// this overlay, such as restyling data it already holds when the moment
  /// changes.
  final OverlaySupportedCapabilities client;

  /// Which of the optional behaviours the SERVER provides for this overlay,
  /// such as serving the tile for a requested instant.
  final OverlaySupportedCapabilities server;

  /// Reads an `OverlayCapabilities` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OverlayCapabilities fromJson(core.Object? json) {
    final map = wire.object(json);
    return OverlayCapabilities(
      client: wire.field(map, 'client', OverlaySupportedCapabilities.fromJson),
      server: wire.field(map, 'server', OverlaySupportedCapabilities.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'client': client.toJson(),
    'server': server.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OverlayCapabilities &&
          other.client == client &&
          other.server == server);

  @core.override
  core.int get hashCode => core.Object.hashAll([client, server]);
}
