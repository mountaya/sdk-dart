import 'dart:math' as math;

import '../contracts/profile_range.dart';
import 'round_half_up.dart';

/// The width and the height of the square a profile is drawn in, the
/// `viewBox` `geo/profile-plot-scale.json` declares.
///
/// A position in it is also a percentage of the box the square is stretched
/// into, so a pin, a band and the curve align by construction.
const double profileViewBox = 100;

/// The headroom above a profile's ceiling, in the square's units, the
/// `topInset` `geo/profile-plot-scale.json` declares, so a summit is not flush
/// against the frame.
const double profileTopInset = 6;

/// The room below a profile's floor, in the square's units, the
/// `bottomInset` `geo/profile-plot-scale.json` declares, so a valley reads as a
/// floor.
const double profileBottomInset = 4;

/// How far down the square a profile's floor is drawn, [profileViewBox] less
/// [profileBottomInset], the `baseline` `geo/profile-plot-scale.json`
/// declares.
const double profileBaseline = profileViewBox - profileBottomInset;

/// The thousandths of a unit a position in a profile's square is rounded to.
const double _plotUnitScale = 1000;

/// Where a profile draws [meters] from the start of the itinerary across its
/// square (`geo.profile.plot-scale`): the window's start at 0 and its end at
/// [profileViewBox], a distance outside the window held to the frame.
///
/// The window is the whole itinerary, `0` to [totalDistance], where none is
/// given, and is read in order; a window or an itinerary of no length draws
/// every distance at 0. The position is rounded to a thousandth of a unit, a
/// half up, finer than any screen resolves.
double profileX(double meters, double totalDistance, [ProfileRange? window]) {
  final span = orderedWindow(window, totalDistance);
  if (!(span.to > span.from)) return 0;
  final fraction = (meters - span.from) / (span.to - span.from);
  return plotUnit(fraction.clamp(0.0, 1.0) * profileViewBox);
}

/// Where a profile's curve draws [meters] across its square, the way [profileX]
/// places it but never held to the frame, so a curve zoomed into a window
/// leaves the frame at the ground's own slope.
///
/// [span] is read as given, in order.
double projectX(double meters, ProfileRange span) {
  final width = span.to - span.from;
  return width > 0
      ? plotUnit((meters - span.from) / width * profileViewBox)
      : 0;
}

/// The window a profile is drawn over, in order: the whole itinerary, from 0
/// to [totalDistance], where none is given.
ProfileRange orderedWindow(ProfileRange? window, double totalDistance) {
  if (window == null) return ProfileRange(from: 0, to: totalDistance);
  return ProfileRange(
    from: math.min(window.from, window.to),
    to: math.max(window.from, window.to),
  );
}

/// A position in a profile's square rounded to a thousandth of a unit, a half
/// up.
double plotUnit(double value) =>
    roundHalfUp(value * _plotUnitScale) / _plotUnitScale;
