// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'metric_range.dart';

/// Elevation summary for a computed route, including altitude bounds, total
/// elevation gain/loss, and gradient extremes.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ElevationSummary {
  /// Creates an `ElevationSummary` from the properties it is given.
  const ElevationSummary({
    this.altitude,
    this.ascent,
    this.descent,
    this.gradient,
  });

  /// Altitude range along the route in meters above sea level.
  final MetricRange? altitude;

  /// Total elevation gain (ascent) in meters.
  final core.double? ascent;

  /// Total elevation loss (descent) in meters.
  final core.double? descent;

  /// Gradient range along the route in degrees. Positive values indicate
  /// uphill, negative values indicate downhill.
  final MetricRange? gradient;

  /// Reads an `ElevationSummary` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ElevationSummary fromJson(core.Object? json) {
    final map = wire.object(json);
    return ElevationSummary(
      altitude: wire.fieldOrNull(map, 'altitude', MetricRange.fromJson),
      ascent: wire.fieldOrNull(map, 'ascent', wire.number),
      descent: wire.fieldOrNull(map, 'descent', wire.number),
      gradient: wire.fieldOrNull(map, 'gradient', MetricRange.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'altitude': ?altitude?.toJson(),
    'ascent': ?ascent,
    'descent': ?descent,
    'gradient': ?gradient?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ElevationSummary &&
          other.altitude == altitude &&
          other.ascent == ascent &&
          other.descent == descent &&
          other.gradient == gradient);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([altitude, ascent, descent, gradient]);
}
