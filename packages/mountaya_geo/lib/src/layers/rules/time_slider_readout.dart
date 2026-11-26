import '../contracts/time_slider_readout.dart';
import '../contracts/time_slider_window.dart';
import 'time_slider_ticks.dart';

/// What a time slider's thumb reads at the stop [value] of [window]
/// (`geo.layers.time-readout`): the instant the stop stands for, and its
/// offset from the stop of the clock's reading, in hours, a stop off the
/// track held to its nearest end.
///
/// No offset reads `layers.timeNow`. An offset under a day reads its whole
/// hours, `layers.timeHoursAhead` after the clock's reading and
/// `layers.timeHoursAgo` before it, and one of a day or more its whole days,
/// truncated toward the clock's reading, so 47 hours ahead is one day ahead,
/// `layers.timeDaysAhead` or `layers.timeDaysAgo`. A day here is
/// [timeSliderDayStops] stops, never a calendar day, so a day ahead reads
/// "in 1 day" and never "tomorrow". Each counted word takes the hours or the
/// days as its count, never below one (`countedText`), and a stop of a track
/// of no instant reads its offset alone.
TimeSliderReadout timeSliderReadout(TimeSliderWindow window, int value) {
  final stop = value.clamp(0, window.maxValue);
  final instant = window.dateAt(stop);
  final hours = stop - window.nowValue;
  if (hours == 0) {
    return TimeSliderReadout(instant: instant, word: 'layers.timeNow');
  }
  final isAhead = hours > 0;
  // `~/` truncates toward zero, which is toward the clock's reading.
  final days = hours ~/ timeSliderDayStops;
  if (days == 0) {
    return TimeSliderReadout(
      instant: instant,
      word: isAhead ? 'layers.timeHoursAhead' : 'layers.timeHoursAgo',
      count: hours.abs(),
    );
  }
  return TimeSliderReadout(
    instant: instant,
    word: isAhead ? 'layers.timeDaysAhead' : 'layers.timeDaysAgo',
    count: days.abs(),
  );
}
