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

import '../wire.dart' as wire;
import 'segment_mode.dart';

/// Parameters for converting a segment to the other way of defining its
/// geometry, which `postItinerarySegmentConvert` takes.
///
/// This is deliberately its own request shape rather than a field on
/// SegmentUpdateParams: a conversion re-derives the geometry (and can fail
/// routing) where a metadata update cannot, so the two have different failure
/// semantics and belong on different operations.
final class SegmentConvertParams {
  /// Creates a `SegmentConvertParams` from the properties it is given.
  const SegmentConvertParams({required this.mode});

  /// How the segment's path is defined, which decides what `geojson` must
  /// carry: `directions` routes between the waypoints of a MultiPoint,
  /// `linestring` keeps the drawn line rather than routing it.
  final SegmentMode mode;

  /// Reads a `SegmentConvertParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static SegmentConvertParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return SegmentConvertParams(
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'mode': mode};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentConvertParams && other.mode == mode);

  @core.override
  core.int get hashCode => core.Object.hashAll([mode]);
}
