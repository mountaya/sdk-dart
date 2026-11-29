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

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;

/// A photograph of the place a waypoint marks.
final class WaypointPhoto {
  /// Creates a `WaypointPhoto` from the properties it is given.
  ///
  /// `caption` is a setter, assigned in a cascade after the type is built.
  WaypointPhoto({required this.url});

  /// Short caption describing the photo. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get caption => _caption?.value;

  /// Assigns `caption`, `null` included, which is then sent.
  set caption(core.String? value) =>
      _caption = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _caption;

  /// Absolute `http` or `https` URL of the image. Any other scheme is rejected:
  /// a renderer turns this into a link a reader clicks or an image a browser
  /// loads, so `javascript:` and `data:` are refused at the API rather than
  /// left for each client to remember.
  final rfc3986.Url url;

  /// Reads a `WaypointPhoto` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointPhoto fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointPhoto(url: wire.field(map, 'url', wire.url));
    if (map.containsKey('caption')) {
      result.caption = wire.fieldOrNull(map, 'caption', wire.string);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_caption case final assigned?) 'caption': assigned.value,
    'url': wire.writeUrl(url),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointPhoto &&
          other._caption == _caption &&
          other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([_caption, url]);
}
