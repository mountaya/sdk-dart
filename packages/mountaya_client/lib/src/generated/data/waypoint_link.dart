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

/// A labelled external link attached to a waypoint.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaypointLink {
  /// Creates a `WaypointLink` from the properties it is given.
  const WaypointLink({this.label, this.url});

  /// Text shown for the link.
  final core.String? label;

  /// Absolute URL the link points to.
  final rfc3986.Url? url;

  /// Reads a `WaypointLink` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointLink fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointLink(
      label: wire.fieldOrNull(map, 'label', wire.string),
      url: wire.fieldOrNull(map, 'url', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'label': ?label,
    'url': ?url,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointLink && other.label == label && other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([label, url]);
}
