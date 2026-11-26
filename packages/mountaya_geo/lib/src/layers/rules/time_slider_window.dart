import '../contracts/time_slider_window.dart';

/// How far before the clock's reading a time slider's track reaches, in
/// hours: an hour short of the three days the Tile API holds a stamped
/// overlay for, so that a request asked at the track's first stop is still
/// inside that window when it arrives.
const int timeWindowPastHours = 71;

/// How far after the clock's reading a time slider's track reaches, in hours:
/// the six days ahead the Tile API holds a stamped overlay for.
const int timeWindowFutureHours = 144;

/// The milliseconds of an hour, which a stop of the track stands for.
const int _hourMilliseconds = 3600000;

/// The farthest a `DateTime` reaches from the epoch, either way, in
/// milliseconds: 100,000,000 days, the range an ECMAScript instant holds too.
const int _farthestMilliseconds = 8640000000000000;

/// The forecast window a time slider spans, laid out around the clock's
/// reading [now] at one stop an hour (`geo.layers.time-window`).
///
/// The track runs from [timeWindowPastHours] before the reading to
/// [timeWindowFutureHours] after it: stop 0 is the earliest instant the
/// time-aware overlays hold, `nowValue`, which is [timeWindowPastHours], the
/// stop of the reading, and `maxValue`, the two summed, the last stop. A stop
/// stands for the track's start plus its hours, and an instant is placed at
/// its nearest stop (`TimeSliderWindow`).
///
/// Where either end of the track would fall more than 8.64e15 milliseconds
/// from the epoch, past the instants a `DateTime` holds, the track holds no
/// instant: it runs from 0 to `maxValue` all the same, every stop stands for
/// none and every instant is placed at `nowValue`, which a slider reads as
/// nothing to place and nothing to commit. A `DateTime` always names an
/// instant, so no reading of a Dart clock reads none.
///
/// It reads no clock: [now] is the caller's, which the elements' layers
/// panel reads through `package:clock`, so a host that pins or replays time
/// moves the window with it.
TimeSliderWindow timeSliderWindow(DateTime now) {
  const maxValue = timeWindowPastHours + timeWindowFutureHours;
  final first =
      now.millisecondsSinceEpoch - timeWindowPastHours * _hourMilliseconds;
  final last = first + maxValue * _hourMilliseconds;
  final holds =
      first >= -_farthestMilliseconds && last <= _farthestMilliseconds;
  return TimeSliderWindow(
    start: holds
        ? DateTime.fromMillisecondsSinceEpoch(first, isUtc: true)
        : null,
    nowValue: timeWindowPastHours,
    maxValue: maxValue,
  );
}
