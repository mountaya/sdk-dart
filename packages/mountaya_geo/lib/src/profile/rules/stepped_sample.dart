import '../contracts/elevation_point.dart';
import '../contracts/profile_range.dart';

/// The index of the sample an assistive technology's step of [by] samples
/// from [cursor] stands on, held to the samples of [points] inside [window]:
/// the window's first sample where no cursor stands, or `null` where the
/// window holds none.
int? steppedSample(
  List<ElevationPoint> points,
  ProfileRange window, {
  required int? cursor,
  required int by,
}) {
  int? first;
  int? last;
  for (final point in points) {
    if (point.distance < window.from || point.distance > window.to) continue;
    first ??= point.index;
    last = point.index;
  }
  if (first == null || last == null) return null;
  return cursor == null ? first : (cursor + by).clamp(first, last);
}
