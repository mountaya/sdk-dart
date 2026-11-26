import 'dart:math' as math;

import '../contracts/placed_span.dart';
import '../contracts/profile_range.dart';
import '../contracts/profile_span.dart';
import 'profile_x.dart';

/// The stretches a profile draws under its chart, its band strip and its
/// section chips, each where it stands, in the order given
/// (`geo.profile.window-spans`), so the two cannot disagree about a stretch at
/// the edge of a zoomed window.
///
/// A stretch of [spans], read in order, is drawn only where it overlaps
/// [window], the whole itinerary of [totalDistance] where none is given, its
/// two ends in either order, and cut at the window's ends, so a band stays
/// under the stretch of curve it describes at any zoom. A stretch the window
/// does not reach, one that only touches an end of it, and one of no length,
/// given or cut, are left out rather than clamped onto the window's edge: a
/// sliver of no width is still announced to a screen reader.
List<PlacedSpan<S>> placeSpans<S extends ProfileSpan<S>>(
  List<S> spans,
  double totalDistance, [
  ProfileRange? window,
]) {
  final shown = orderedWindow(window, totalDistance);
  final placed = <PlacedSpan<S>>[];
  for (var index = 0; index < spans.length; index++) {
    final span = spans[index];
    final from = math.min(span.from, span.to);
    final to = math.max(span.from, span.to);
    if (to <= shown.from || from >= shown.to) continue;
    final start = profileX(from, totalDistance, window);
    final end = profileX(to, totalDistance, window);
    if (!(end > start)) continue;
    placed.add(
      PlacedSpan(
        span: span,
        index: index,
        from: from,
        to: to,
        start: start,
        end: end,
      ),
    );
  }
  return placed;
}
