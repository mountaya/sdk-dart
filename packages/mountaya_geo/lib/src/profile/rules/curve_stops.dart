import 'dart:math' as math;

import '../contracts/curve_color.dart';
import '../contracts/curve_stop.dart';
import '../contracts/profile_range.dart';
import 'curve_spans.dart';
import 'profile_x.dart';

/// The gradient a profile's curve is painted with from coloured [stretches] of
/// the itinerary (`geo.profile.curve-stops`), its stops in offset order, each
/// a fraction of the plot's width from 0 to 1.
///
/// The stretches are read in distance order, one of no length left out, and
/// where two overlap the earlier keeps the shared ground. Each is placed where
/// [profileX] draws its two ends, held to the frame, and painted between two
/// stops of its colour at its two edges, so every change of colour is a hard
/// edge of two stops at one offset rather than a blend. Ground no stretch
/// covers is two stops of no colour, which a renderer paints in its own
/// accent, and a colour stated twice at one offset, two stretches of one
/// colour meeting, is stated once. It is empty, no gradient at all, where no
/// stretch keeps a length in the frame: the signal to paint the curve in one
/// colour.
List<CurveStop> curveStops(
  List<CurveColor> stretches,
  double totalDistance, [
  ProfileRange? window,
]) {
  final stops = <(double, String?)>[];
  var cursor = 0.0;
  for (final span in curveSpans(stretches)) {
    final start = math.max(profileX(span.from, totalDistance, window), cursor);
    final end = profileX(span.to, totalDistance, window);
    if (!(end > start)) continue;
    if (start > cursor) {
      stops
        ..add((cursor, null))
        ..add((start, null));
    }
    stops
      ..add((start, span.color))
      ..add((end, span.color));
    cursor = end;
  }
  if (stops.isEmpty) return const [];
  if (cursor < profileViewBox) {
    stops
      ..add((cursor, null))
      ..add((profileViewBox, null));
  }
  final kept = <CurveStop>[];
  for (var index = 0; index < stops.length; index++) {
    final stop = stops[index];
    if (index > 0) {
      final before = stops[index - 1];
      if (before.$2 == stop.$2 && before.$1 == stop.$1) continue;
    }
    kept.add(CurveStop(offset: stop.$1 / profileViewBox, color: stop.$2));
  }
  return kept;
}
