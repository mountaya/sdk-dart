import 'package:meta/meta.dart';

/// One tick of a time slider's track (`geo.layers.time-slider`): its stop,
/// and the word it carries, or none for a bare one.
///
/// Two are equal where both members are.
@immutable
final class TimeSliderTick {
  /// The tick at the stop [value], carrying the word at [word] where one is
  /// given.
  const TimeSliderTick({required this.value, this.word});

  /// The tick's stop of the track.
  final int value;

  /// The path of the word the tick carries, its section and its key joined
  /// by dots, `layers.timeNow`, as `ElementsScope.word` reads one, or `null`
  /// for a bare tick.
  final String? word;

  @override
  bool operator ==(Object other) =>
      other is TimeSliderTick && other.value == value && other.word == word;

  @override
  int get hashCode => Object.hash(value, word);

  @override
  String toString() => 'TimeSliderTick($value, word: $word)';
}
