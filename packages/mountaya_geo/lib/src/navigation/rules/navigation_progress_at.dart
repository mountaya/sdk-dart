import 'dart:math' as math;

import '../../camera/rules/names_place.dart';
import '../../corridor/contracts/segment_foot.dart';
import '../../corridor/rules/foot_around.dart';
import '../../corridor/rules/meters_per_degree_mean_sphere.dart';
import '../contracts/followed_route.dart';
import '../contracts/navigation_progress.dart';
import '../contracts/navigation_remainder.dart';

/// Where a traveller at [position] stands on the [route] they follow, and how
/// far and how long they have left, to the next maneuver and to the arrival
/// (`geo.navigation.progress`).
///
/// Every distance along the route is its great-circle measurement, the
/// `cumulativeMeters` of its line, and a step's own `distance` is never read,
/// so the two remainders are lengths of one line and the second is never
/// shorter than the first. Each stretch of the line, from one vertex to the
/// next, is placed in the local plane on the mean sphere around the position,
/// as a corridor is measured, and the position is projected onto it, clamped
/// to its ends; a vertex that names no place ends no stretch, which runs from
/// the vertex before it that names one to the next that does, as every walk of
/// a line reads it. Only a stretch that ends at or past [previous] is
/// considered, so the return leg of an out-and-back is not mistaken for the
/// way out and a loop's start stays its start until the traveller has come
/// round. Of those, the nearest foot wins, and of feet equally near, the one
/// on the earliest stretch, so a traveller standing on a maneuver's vertex is
/// told that maneuver rather than the one after it. A foot at fraction t of
/// the stretch from vertex i to vertex j stands at `d[i] + t * (d[j] - d[i])`,
/// and exactly at `d[j]` at its far end, and progress never moves back: a
/// foot behind [previous] stands at [previous].
///
/// The current step is the one whose range holds the foot's stretch, its
/// `fromIndex` at most i and its `toIndex` greater than i, so a step of one
/// vertex is never current, and the next maneuver is the following step's,
/// none after the last. A route with no stretch, one of a single vertex,
/// stands at 0, in its last step. A remainder's duration is the current
/// step's duration times the share of its measured length still ahead, none
/// where it measures nothing, plus, to the arrival, the whole duration of
/// every later step, added in travel order, and it is `null` where a step it
/// reads states none.
///
/// [route] is the route followed, as `followedRouteOf` answers it. [position]
/// is the traveller's `[longitude, latitude]`, in degrees; one that names no
/// place has no foot to measure from, and reads `NaN` for every figure it
/// measures, standing in the step that holds the first stretch ahead of
/// [previous]. [previous] is the progress the last position read, in meters
/// along the route, 0 on a route just received; it is held within the route's
/// length, and `NaN` reads as 0.
NavigationProgress navigationProgressAt(
  FollowedRoute route,
  List<double> position, {
  required double previous,
}) => _readingAt(
  route,
  position,
  previous: previous,
  measuringEveryStretch: false,
).progress;

/// What the route-following machine reads at each position, in one pass over
/// the [route]'s stretches: where the traveller stands on it, as
/// `navigationProgressAt` answers for [position] and [previous], and how far
/// [position] is from the route's line, as `metersToRoute` answers for that
/// line alone, [double.infinity] for a position that names no place.
///
/// Both read the foot of the position on each stretch, measured once: the
/// distance is the nearest foot of every stretch, behind [previous] and ahead
/// of it alike, and the progress the nearest of those that end at or past it.
/// Every stretch is read, with no window from [previous]: the distance reads
/// every stretch whatever the progress reads, and the nearest stretch ahead
/// lies any distance along a route that comes back near itself. The walk reads
/// the vertices the route flattened when it was followed, its `placed`, and
/// writes each foot over the last, so it allocates nothing per stretch.
({NavigationProgress progress, double metersToRoute}) navigationReadingAt(
  FollowedRoute route,
  List<double> position, {
  required double previous,
}) => _readingAt(
  route,
  position,
  previous: previous,
  measuringEveryStretch: true,
);

/// [navigationReadingAt], measuring the stretches behind [previous] only
/// where [measuringEveryStretch], since the progress reads none of them: the
/// distance it answers is the route's only where they are measured.
({NavigationProgress progress, double metersToRoute}) _readingAt(
  FollowedRoute route,
  List<double> position, {
  required double previous,
  required bool measuringEveryStretch,
}) {
  final steps = route.steps;
  final measured = route.measured;
  final total = measured.isEmpty ? 0.0 : measured.last;
  final behind = previous.isNaN
      ? 0.0
      : math.min(math.max(previous, 0.0), total);
  // A position written short is read as one at no number, so every figure it
  // measures is `NaN`.
  final pointLongitude = position.isNotEmpty ? position[0] : double.nan;
  final pointLatitude = position.length > 1 ? position[1] : double.nan;
  final metersPerDegreeLongitude = metersPerDegreeLongitudeAt(pointLatitude);

  // The vertices that name a place, flattened when the route was followed: a
  // stretch runs from one of them to the next, so a vertex that names none
  // ends no stretch.
  final placed = route.placed;
  final indices = placed.indices;
  final longitudes = placed.longitudes;
  final latitudes = placed.latitudes;
  final meters = placed.meters;
  final foot = SegmentFoot();

  var stretchStart = -1;
  var stretchEnd = -1;
  var nearest = double.infinity;
  var toRoute = double.infinity;
  var fraction = 0.0;
  for (var end = 1; end < indices.length; end += 1) {
    final passed = meters[end] < behind;
    if (passed && !measuringEveryStretch) continue;
    final start = end - 1;
    footAround(
      foot,
      pointLongitude,
      pointLatitude,
      metersPerDegreeLongitude,
      longitudes[start],
      latitudes[start],
      longitudes[end],
      latitudes[end],
    );
    final distance = foot.distance;
    if (distance < toRoute) toRoute = distance;
    // A stretch already passed is never projected onto.
    if (passed) continue;
    // Strictly nearer, so of feet equally near the earliest stretch's stands.
    if (stretchStart < 0 || distance < nearest) {
      stretchStart = indices[start];
      stretchEnd = indices[end];
      nearest = distance;
      fraction = foot.fraction;
    }
  }

  var along = 0.0;
  if (stretchStart >= 0) {
    final start = measured[stretchStart];
    final end = measured[stretchEnd];
    // A foot on a stretch's far end stands exactly where the next stretch
    // starts, so a traveller on a maneuver's vertex is told no distance to
    // it, rather than a rounding of one.
    final foot = fraction == 1.0 ? end : start + fraction * (end - start);
    along = math.max(foot, behind);
  }

  final holding = steps.indexWhere(
    (step) => step.fromIndex <= stretchStart && stretchStart < step.toIndex,
  );
  final step = holding < 0 ? steps.length - 1 : holding;
  final current = step >= 0 ? steps[step] : null;
  final stepStart = current == null
      ? 0.0
      : _measuredAt(measured, current.fromIndex, 0);
  final stepEnd = current == null
      ? total
      : _measuredAt(measured, current.toIndex, total);
  final toManeuverDistance = math.max(0.0, stepEnd - along);
  final stepLength = stepEnd - stepStart;
  final share = stepLength > 0 ? toManeuverDistance / stepLength : 0.0;
  final toManeuverDuration = switch (current?.duration) {
    final double duration => duration * share,
    null => null,
  };

  var toArrivalDuration = toManeuverDuration;
  for (var later = step + 1; later < steps.length; later += 1) {
    final duration = steps[later].duration;
    toArrivalDuration = toArrivalDuration == null || duration == null
        ? null
        : toArrivalDuration + duration;
  }

  return (
    progress: NavigationProgress(
      along: along,
      step: step,
      next: step + 1 < steps.length ? step + 1 : null,
      toManeuver: NavigationRemainder(
        distance: toManeuverDistance,
        duration: toManeuverDuration,
      ),
      toArrival: NavigationRemainder(
        distance: math.max(0.0, total - along),
        duration: toArrivalDuration,
      ),
    ),
    metersToRoute: namesPlace(position) ? toRoute : double.infinity,
  );
}

/// The distance along the line to the vertex at [index], or [fallback] where
/// the line holds no such vertex.
double _measuredAt(List<double> measured, int index, double fallback) =>
    index >= 0 && index < measured.length ? measured[index] : fallback;
