import 'package:meta/meta.dart';

/// What a time slider's thumb reads at a stop of its track
/// (`geo.layers.time-readout`): the instant the stop stands for, and its
/// offset from the clock's reading, as the word that states it and the count
/// a counted word takes.
///
/// A tooltip writes [instant] through the locale services, then ` · `, then
/// the offset: the word at [word], counted by [count] where the word counts.
///
/// Two are equal where every member is, the instants compared as moments.
@immutable
final class TimeSliderReadout {
  /// The readout of [instant], offset by the word at [word] and its [count].
  const TimeSliderReadout({
    required this.instant,
    required this.word,
    this.count,
  });

  /// The instant the stop stands for, in UTC, or `null` on a track of no
  /// instant, whose readout is its offset alone.
  final DateTime? instant;

  /// The path of the word stating the offset, `layers.timeNow` at the clock's
  /// reading, `layers.timeHoursAhead` or `layers.timeHoursAgo` under a day,
  /// and `layers.timeDaysAhead` or `layers.timeDaysAgo` from a day on.
  final String word;

  /// The whole hours or days the counted [word] takes as its count, never
  /// below one, or `null` for `layers.timeNow`, which counts nothing.
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is TimeSliderReadout &&
      other.word == word &&
      other.count == count &&
      switch ((other.instant, instant)) {
        (null, null) => true,
        (final DateTime a?, final DateTime b?) => a.isAtSameMomentAs(b),
        _ => false,
      };

  @override
  int get hashCode => Object.hash(instant?.microsecondsSinceEpoch, word, count);

  @override
  String toString() =>
      'TimeSliderReadout(instant: ${instant?.toUtc()}, word: $word, '
      'count: $count)';
}
