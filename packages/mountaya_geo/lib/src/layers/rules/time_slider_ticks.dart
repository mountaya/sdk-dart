import '../contracts/time_slider_tick.dart';
import '../contracts/time_slider_window.dart';

/// How many stops of a time slider's track make a day: one stop an hour.
const int timeSliderDayStops = 24;

/// The days of a time slider whose ticks carry a word, each counted in whole
/// days from the stop of the clock's reading, with the path of its word:
/// two days back, the reading, two days ahead and five days ahead.
const Map<int, String> timeSliderLabelledDays = {
  -2: 'layers.timeMinus2d',
  0: 'layers.timeNow',
  2: 'layers.timePlus2d',
  5: 'layers.timePlus5d',
};

/// The ticks of a time slider over [window] (`geo.layers.time-slider`): the
/// stop of the clock's reading and every whole day either side of it, as far
/// as the track runs, in the track's order, so the track reads as a coarse
/// calendar.
///
/// A tick of a day [timeSliderLabelledDays] names carries its word, so a
/// reader has fixed anchors to read the track by, and every other tick is
/// bare: the thumb's readout states the exact moment (`timeSliderReadout`).
/// The ticks are the track's and no clock's, so a track of no instant ticks
/// the same stops.
List<TimeSliderTick> timeSliderTicks(TimeSliderWindow window) {
  final now = window.nowValue;
  return [
    for (
      var value = now % timeSliderDayStops;
      value <= window.maxValue;
      value += timeSliderDayStops
    )
      TimeSliderTick(
        value: value,
        word: timeSliderLabelledDays[(value - now) ~/ timeSliderDayStops],
      ),
  ];
}
