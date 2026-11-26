import 'package:meta/meta.dart';

/// The milliseconds of an hour, which a stop of the track stands for.
const int _hourMilliseconds = 3600000;

/// The forecast window a time slider spans, laid out around one clock reading
/// at one stop an hour (`geo.layers.time-window`), as `timeSliderWindow` lays
/// it out.
///
/// A stop is a whole number of hours from the track's start: stop 0 is the
/// earliest instant the time-aware overlays hold, [nowValue] the stop that
/// stands for the clock's reading, and [maxValue] the last. A track has an
/// instant at every stop or at none, which [start] says: a track that would
/// reach past the instants a `DateTime` holds lays out the same stops with no
/// instant, every stop standing for none and every instant placed at
/// [nowValue].
///
/// ```dart
/// final window = timeSliderWindow(clock.now());
/// final value = window.valueAt(selection.state.instant);
/// final later = window.dateAt(value + 6);
/// ```
///
/// Two are equal where their stops are and their starts are one moment, or
/// both none.
@immutable
final class TimeSliderWindow {
  /// The track starting at [start], its stop [nowValue] standing for the
  /// clock's reading and its last stop [maxValue]; `timeSliderWindow` builds
  /// it.
  @internal
  const TimeSliderWindow({
    required this.start,
    required this.nowValue,
    required this.maxValue,
  });

  /// The instant stop 0 stands for, or `null` for a track of no instant.
  final DateTime? start;

  /// The stop that stands for the clock's reading.
  final int nowValue;

  /// The last stop: the track's whole length, in hours.
  final int maxValue;

  /// The instant the stop [value] stands for, the track's start plus its
  /// hours, a stop off the track held to its nearest end, in UTC; `null` on a
  /// track of no instant.
  DateTime? dateAt(int value) {
    final start = this.start;
    if (start == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      start.millisecondsSinceEpoch +
          value.clamp(0, maxValue) * _hourMilliseconds,
      isUtc: true,
    );
  }

  /// The stop [instant] is placed at: its nearest stop, a half hour going to
  /// the later one, and an instant off the track at its nearest end, so a pin
  /// the window has moved past still places a thumb.
  ///
  /// No pin, `null`, is placed at [nowValue], and so is every instant on a
  /// track of no instant.
  int valueAt(DateTime? instant) {
    final start = this.start;
    if (start == null || instant == null) return nowValue;
    final reach =
        instant.millisecondsSinceEpoch -
        start.millisecondsSinceEpoch +
        _hourMilliseconds ~/ 2;
    // Dart's `%` on integers is never negative, so this floors.
    final stop = (reach - reach % _hourMilliseconds) ~/ _hourMilliseconds;
    return stop.clamp(0, maxValue);
  }

  @override
  bool operator ==(Object other) =>
      other is TimeSliderWindow &&
      other.nowValue == nowValue &&
      other.maxValue == maxValue &&
      switch ((other.start, start)) {
        (null, null) => true,
        (final DateTime a?, final DateTime b?) => a.isAtSameMomentAs(b),
        _ => false,
      };

  @override
  int get hashCode =>
      Object.hash(start?.microsecondsSinceEpoch, nowValue, maxValue);

  @override
  String toString() =>
      'TimeSliderWindow(start: ${start?.toUtc()}, nowValue: $nowValue, '
      'maxValue: $maxValue)';
}
