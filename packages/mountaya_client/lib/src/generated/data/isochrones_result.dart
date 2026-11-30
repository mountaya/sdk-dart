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
import 'isochrone.dart';

/// Result of an isochrones computation.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class IsochronesResult {
  /// Creates an `IsochronesResult` from the properties it is given.
  const IsochronesResult({this.isochrones});

  /// List of computed isochrones: one per location and range value, in the
  /// order the routing engine returns them. Read each one's `value` rather than
  /// relying on its position.
  final core.List<Isochrone>? isochrones;

  /// Reads an `IsochronesResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static IsochronesResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return IsochronesResult(
      isochrones: wire.fieldOrNull(
        map,
        'isochrones',
        wire.listOf(Isochrone.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'isochrones': ?wire.orNull(
      isochrones,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is IsochronesResult && wire.same(other.isochrones, isochrones));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(isochrones)]);
}
