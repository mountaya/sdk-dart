// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;

/// A labelled external link attached to a waypoint.
final class WaypointLink {
  /// Creates a `WaypointLink` from the properties it is given.
  const WaypointLink({required this.label, required this.url});

  /// Text shown for the link. Trimmed of leading and trailing whitespace, and
  /// refused with a 400 when nothing is left.
  final core.String label;

  /// Absolute `http` or `https` URL the link points to. Any other scheme is
  /// rejected: a renderer turns this into a link a reader clicks or an image a
  /// browser loads, so `javascript:` and `data:` are refused at the API rather
  /// than left for each client to remember.
  final rfc3986.Url url;

  /// Reads a `WaypointLink` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointLink fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointLink(
      label: wire.field(map, 'label', wire.string),
      url: wire.field(map, 'url', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'label': label,
    'url': wire.writeUrl(url),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointLink && other.label == label && other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([label, url]);
}
