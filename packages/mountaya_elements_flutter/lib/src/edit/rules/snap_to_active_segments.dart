import '../contracts/edit_snap.dart';
import '../contracts/screen_projection.dart';

/// The radius of an edit's magnet, in the screen's logical pixels: a point
/// the pointer holds within it of a line is placed on the line
/// (`map.edit.snap`).
const double snapThresholdPx = 40;

/// Places a point the pointer holds at [position]: on the nearest point of
/// any edge of [segments], the lines of the itinerary being edited, where that
/// point lies within [thresholdPx] of the pointer, the threshold itself
/// included, and under the pointer otherwise (`map.edit.snap`).
///
/// Every distance is measured on the screen, through [projection], and the
/// nearest point of an edge is held to the edge's ends, so beyond an end the
/// end is nearest. The edges are read in order, line by line, and of two at
/// one distance the first is kept. A line of one position has no edge, and no
/// line at all leaves the pointer where it is without reading the projection.
/// A position missing a coordinate reads it as 0, and a distance that is no
/// number, from a position that names no place, is never the nearest, so such
/// a pointer is left where it is.
EditSnap snapToActiveSegments(
  List<double> position,
  List<List<List<double>>> segments,
  ScreenProjection projection, {
  double thresholdPx = snapThresholdPx,
}) {
  if (segments.isEmpty) return EditSnap(position, isSnapped: false);
  final pointer = _pixel(projection.point(_lngLat(position)));
  _Pixel? nearest;
  var nearestSquared = double.infinity;
  for (final line in segments) {
    if (line.length < 2) continue;
    for (var index = 1; index < line.length; index += 1) {
      final start = _pixel(projection.point(_lngLat(line[index - 1])));
      final end = _pixel(projection.point(_lngLat(line[index])));
      final foot = _footOnEdge(pointer, start, end);
      final squared = _squaredDistance(pointer, foot);
      if (squared < nearestSquared) {
        nearestSquared = squared;
        nearest = foot;
      }
    }
  }
  if (nearest == null || nearestSquared > thresholdPx * thresholdPx) {
    return EditSnap(position, isSnapped: false);
  }
  return EditSnap(
    _lngLat(projection.position([nearest.x, nearest.y])),
    isSnapped: true,
  );
}

/// A point of the screen as its two coordinates.
typedef _Pixel = ({double x, double y});

/// A position's longitude and latitude, each 0 where the position states
/// none.
List<double> _lngLat(List<double> position) => [
  position.isNotEmpty ? position[0] : 0,
  position.length > 1 ? position[1] : 0,
];

/// A point of the screen as its two coordinates, each 0 where the point
/// states none.
_Pixel _pixel(List<double> point) =>
    (x: point.isNotEmpty ? point[0] : 0, y: point.length > 1 ? point[1] : 0);

/// The point of the edge from [start] to [end] nearest [point]: the foot of the
/// perpendicular, held to the edge's ends, and the start of an edge of no
/// length.
///
/// A parameter that is no number stays one, as the foot it names.
_Pixel _footOnEdge(_Pixel point, _Pixel start, _Pixel end) {
  final dx = end.x - start.x;
  final dy = end.y - start.y;
  final squaredLength = dx * dx + dy * dy;
  if (squaredLength == 0) return start;
  final along =
      ((point.x - start.x) * dx + (point.y - start.y) * dy) / squaredLength;
  final held = along > 0
      ? (along < 1 ? along : 1.0)
      : along.isNaN
      ? along
      : 0.0;
  return (x: start.x + held * dx, y: start.y + held * dy);
}

/// The square of the distance between two points of the screen.
double _squaredDistance(_Pixel a, _Pixel b) {
  final dx = a.x - b.x;
  final dy = a.y - b.y;
  return dx * dx + dy * dy;
}
