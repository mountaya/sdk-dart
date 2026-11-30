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

/// Geographic bounding box with a display name, used to define a named region
/// on the map.
final class Boundaries {
  /// Creates a `Boundaries` from the properties it is given.
  const Boundaries({required this.bbox, required this.name});

  /// Bounding box as [minLongitude, minLatitude, maxLongitude, maxLatitude] in
  /// WGS 84 decimal degrees. This is the flat four-tuple every bounding box on
  /// every Mountaya surface uses, so a client reads one shape everywhere.
  /// Exactly four numbers, longitude first in each pair; the minimum corner
  /// comes first.
  ///
  /// The bound is WGS 84's own: a coordinate outside it names no point on
  /// Earth, and this box is evaluated on every tile request that carries one,
  /// so a nonsensical value is not merely inert. `items` holds the widest of
  /// the two ranges because a tuple's positions cannot be typed apart in JSON
  /// Schema; the per-position latitude range is enforced where the box is
  /// written.
  final core.List<core.double> bbox;

  /// Display name of the bounded region. Bounded in length because it is stored
  /// per organization and echoed back on every settings read.
  final core.String name;

  /// Reads a `Boundaries` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Boundaries fromJson(core.Object? json) {
    final map = wire.object(json);
    return Boundaries(
      bbox: wire.field(map, 'bbox', wire.listOf(wire.number)),
      name: wire.field(map, 'name', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'bbox': bbox, 'name': name};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Boundaries &&
          wire.same(other.bbox, bbox) &&
          other.name == name);

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(bbox), name]);
}
