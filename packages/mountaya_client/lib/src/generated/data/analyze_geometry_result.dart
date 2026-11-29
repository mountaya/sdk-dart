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

import '../wire.dart' as wire;
import 'geometry_analysis.dart';

/// The result of `analyzeGeometry`.
///
/// It wraps `GeometryAnalysis` rather than returning it directly, which is how
/// it carries `duration` beside the analysis without changing the type that
/// `DirectionsRoute` and `SuggestionRoute` also expose as `analysis`. Every
/// other query on this API returns a `*Result` for the same reason.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class AnalyzeGeometryResult {
  /// Creates an `AnalyzeGeometryResult` from the properties it is given.
  const AnalyzeGeometryResult({this.analysis, this.duration});

  /// The analysis of the submitted geometry: elevation, slope, surface, way
  /// type, trail difficulty and route-level advisories.
  ///
  /// A stretch the routing engine fails to classify on Mountaya's side is
  /// reported as one UNKNOWN segment, as a stretch it has no data for is, and
  /// the field then carries an INTERNAL_ERROR entry in `errors` beside the
  /// analysis, which keeps everything else it read. Such a request is recorded
  /// as a failure (5xx), so it counts toward neither the monthly allowance nor
  /// an invoice.
  final GeometryAnalysis? analysis;

  /// Estimated travel duration of the submitted geometry in seconds, over the
  /// terrain the analysis just read.
  ///
  /// It is the same travel-time model, over the same ground, that `directions`
  /// and `suggestions` report, so a freehand line previewed here and the
  /// segment it becomes agree. Integrating `analysis.speedInfo` over the
  /// geometry reproduces this number exactly. Example: 18720.0 for a 5h12m
  /// line.
  final core.double? duration;

  /// Reads an `AnalyzeGeometryResult` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AnalyzeGeometryResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return AnalyzeGeometryResult(
      analysis: wire.fieldOrNull(map, 'analysis', GeometryAnalysis.fromJson),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'analysis': ?analysis?.toJson(),
    'duration': ?duration,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AnalyzeGeometryResult &&
          other.analysis == analysis &&
          other.duration == duration);

  @core.override
  core.int get hashCode => core.Object.hashAll([analysis, duration]);
}
