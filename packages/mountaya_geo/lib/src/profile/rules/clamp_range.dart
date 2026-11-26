import 'dart:math' as math;

import '../contracts/profile_range.dart';

/// The narrowest window a profile is drawn over, the `minSpanMeters`
/// `geo/profile-window-clamp.json` declares, its one home in the contract: a
/// window narrower than a hundred meters shows a curve no reader can follow.
const double minRangeSpanMeters = 100;

/// The window a profile draws for the [window] asked of it
/// (`geo.profile.window-clamp`): ordered, held inside the itinerary of
/// [totalDistance], and never narrower than [minRangeSpanMeters].
///
/// A narrower one is widened forward from its start where the itinerary has
/// room and back from the itinerary's end where it does not, so a window
/// dragged to the very end stays there. An end that is no number reads as the
/// itinerary's end on that side, `from` its start and `to` its finish, and an
/// infinite end is held to the itinerary like any other. An itinerary shorter
/// than the minimum is its own whole width, and one of no length, or whose
/// length is no number, has a window of no length at 0. A handle dragged past
/// its partner swaps the two rather than inverting the window, and a window a
/// caller states comes back as the one the chart will draw, so a controlled
/// window and one the element moves itself behave the same.
ProfileRange clampRange(ProfileRange window, double totalDistance) {
  final span = totalDistance.isNaN ? 0.0 : math.max(0.0, totalDistance);
  if (!(span > 0)) return const ProfileRange(from: 0, to: 0);
  final start = window.from.isNaN ? 0.0 : window.from;
  final end = window.to.isNaN ? span : window.to;
  final low = math.max(0.0, math.min(start, end));
  final high = math.min(span, math.max(start, end));
  final minimum = math.min(minRangeSpanMeters, span);
  if (high - low >= minimum) return ProfileRange(from: low, to: high);
  final from = math.max(0.0, math.min(low, span - minimum));
  return ProfileRange(from: from, to: from + minimum);
}
