import '../contracts/profile_range.dart';
import '../contracts/profile_window_part.dart';
import 'clamp_range.dart';

/// The window a drag over a profile's navigator leaves, the [part] of [held]
/// grabbed where the drag started, at [grabbedAt] meters along the itinerary
/// of [totalDistance], and dragged to [at].
///
/// A drag of an end moves that end to [at], its partner standing; one of the
/// whole window moves it by the distance dragged, keeping its span and held
/// to the itinerary, so it stops at either end rather than shrinking. The
/// window is then held by [clampRange], so an end dragged past its partner
/// swaps the two and a window narrower than the narrowest is widened.
ProfileRange movedWindow(
  ProfileRange held,
  ProfileWindowPart part, {
  required double grabbedAt,
  required double at,
  required double totalDistance,
}) {
  final moved = switch (part) {
    ProfileWindowPart.start => ProfileRange(from: at, to: held.to),
    ProfileWindowPart.end => ProfileRange(from: held.from, to: at),
    ProfileWindowPart.whole => () {
      final span = held.to - held.from;
      final upper = totalDistance - span < 0 ? 0.0 : totalDistance - span;
      final from = (held.from + at - grabbedAt).clamp(0.0, upper).toDouble();
      return ProfileRange(from: from, to: from + span);
    }(),
  };
  return clampRange(moved, totalDistance);
}
