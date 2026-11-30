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

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;

/// A photograph of the place a waypoint marks.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaypointPhoto {
  /// Creates a `WaypointPhoto` from the properties it is given.
  const WaypointPhoto({this.url, this.caption});

  /// Absolute URL of the image.
  final rfc3986.Url? url;

  /// Short caption describing the photo; null when not provided.
  final core.String? caption;

  /// Reads a `WaypointPhoto` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointPhoto fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointPhoto(
      url: wire.fieldOrNull(map, 'url', wire.url),
      caption: wire.fieldOrNull(map, 'caption', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'url': ?url,
    'caption': ?caption,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointPhoto && other.url == url && other.caption == caption);

  @core.override
  core.int get hashCode => core.Object.hashAll([url, caption]);
}
