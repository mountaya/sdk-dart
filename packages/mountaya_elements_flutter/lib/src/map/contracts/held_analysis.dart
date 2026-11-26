import 'package:meta/meta.dart';

import 'analysis_kind.dart';
import 'camera_fit.dart';

/// What a map holds of a Data API result it drew, enough for an edit to merge
/// a patch onto and redraw: its [kind], the [input] it was asked with, `null`
/// where the result was handed over, the [result], and the options it is
/// drawn under (`map.analysis.edit`).
@immutable
final class HeldAnalysis {
  /// A result of [kind] asked with [input].
  const HeldAnalysis({
    required this.kind,
    required this.input,
    required this.result,
    required this.chosen,
    required this.fit,
  });

  /// The result's kind.
  final AnalysisKind kind;

  /// The input the result was asked with, or `null` where it was handed over.
  final Object? input;

  /// The result drawn.
  final Object result;

  /// The suggested itinerary drawn solid, by its place in the result.
  final int chosen;

  /// How the camera frames the result once it is drawn, or `null` for no fit.
  final CameraFit? fit;

  /// Returns this result drawn with [chosen] and [fit] where they are given.
  HeldAnalysis withOptions({int? chosen, CameraFit? fit}) => HeldAnalysis(
    kind: kind,
    input: input,
    result: result,
    chosen: chosen ?? this.chosen,
    fit: fit ?? this.fit,
  );

  @override
  String toString() =>
      'HeldAnalysis(${kind.id}, input: $input, result: $result, chosen: '
      '$chosen, fit: $fit)';
}
