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
import 'directions_route.dart';

/// Result of a directions computation, containing one or more possible routes.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class DirectionsResult {
  /// Creates a `DirectionsResult` from the properties it is given.
  const DirectionsResult({this.routes});

  /// List of computed routes between the provided waypoints.
  final core.List<DirectionsRoute>? routes;

  /// Reads a `DirectionsResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static DirectionsResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return DirectionsResult(
      routes: wire.fieldOrNull(
        map,
        'routes',
        wire.listOf(DirectionsRoute.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'routes': ?wire.orNull(routes, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is DirectionsResult && wire.same(other.routes, routes));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(routes)]);
}
