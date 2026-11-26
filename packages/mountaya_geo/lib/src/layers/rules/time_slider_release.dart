import '../contracts/time_slider_release.dart';
import '../contracts/time_slider_window.dart';

/// What a release of a time slider's thumb on the stop [value] of [window]
/// commits (`geo.layers.time-slider`): no pin on the stop of the clock's
/// reading, so every surface that reads the time follows the clock again,
/// where a pin would hold the moment the clock read as the slider was laid
/// out; the instant the stop stands for on any other, a stop off the track
/// held to its nearest end; and nothing at all, `null`, on a track of no
/// instant, whose slider is held.
TimeSliderRelease? timeSliderRelease(TimeSliderWindow window, int value) {
  final stop = value.clamp(0, window.maxValue);
  final instant = window.dateAt(stop);
  if (instant == null) return null;
  return TimeSliderRelease(pin: stop == window.nowValue ? null : instant);
}
