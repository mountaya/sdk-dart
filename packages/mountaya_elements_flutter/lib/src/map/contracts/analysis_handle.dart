import 'package:meta/meta.dart';

/// What drawing a Data API result answers: the [id] the map draws it under,
/// which its edit and its removal name, and the [result] itself, the client's
/// answer or the one handed over (`map.analysis.slots`).
@immutable
final class AnalysisHandle<R> {
  /// A result drawn under [id].
  const AnalysisHandle({required this.id, required this.result});

  /// The id the result is drawn under.
  final String id;

  /// The result drawn.
  final R result;

  @override
  bool operator ==(Object other) =>
      other is AnalysisHandle<R> && other.id == id && other.result == result;

  @override
  int get hashCode => Object.hash(id, result);

  @override
  String toString() => 'AnalysisHandle($id, $result)';
}
