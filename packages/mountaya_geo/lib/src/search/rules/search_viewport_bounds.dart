import 'dart:math' as math;

import '../../camera/rules/names_place.dart';
import '../../longitude/rules/wrap_longitude.dart';

/// The widest span, in degrees, a viewport-restricted search asks about on
/// either axis (`geo.search.viewport-bounds`).
const double searchBoundsMaxSpanDegrees = 90;

/// The least the cosine of the centre's latitude narrows a search's latitude
/// span by, so a box near a pole still spans a twentieth of its longitude span
/// rather than nothing (`geo.search.viewport-bounds`).
const double searchBoundsCosineFloor = 0.05;

/// The longitude of the antimeridian.
const double _longitudeLimit = 180;

/// The latitude of a pole.
const double _latitudeLimit = 90;

/// The degrees of one turn.
const double _degreesPerTurn = 360;

/// The box `[west, south, east, north]` a viewport-restricted search sends for
/// a camera at [center], `[longitude, latitude]`, and [zoom]
/// (`geo.search.viewport-bounds`).
///
/// The centre's longitude is wrapped into [-180, 180) and its latitude held
/// within [-90, 90]; the longitude span is `360 / 2^zoom` degrees, at most
/// [searchBoundsMaxSpanDegrees]; the latitude span is that times the cosine of
/// the centre's latitude, the cosine at least [searchBoundsCosineFloor]; and
/// each edge is half its span from the centre, held within [-180, 180] and
/// [-90, 90], so the box never crosses the antimeridian or a pole. At zoom 12
/// over the Mont Blanc valley it spans 0.088 degrees of longitude.
///
/// Four `NaN`s for a centre that names no place, and `NaN` wherever [zoom] is
/// no number: the holds keep a `NaN` rather than read it as an edge.
List<double> searchViewportBounds(List<double> center, double zoom) {
  if (!namesPlace(center)) return List.filled(4, double.nan);
  final longitude = wrapLongitude(center[0]);
  final latitude = _hold(center[1], _latitudeLimit);
  final span = math.min(
    _degreesPerTurn / math.pow(2, zoom),
    searchBoundsMaxSpanDegrees,
  );
  final latitudeSpan =
      span *
      math.max(searchBoundsCosineFloor, math.cos(latitude * math.pi / 180));
  return [
    _hold(longitude - span / 2, _longitudeLimit),
    _hold(latitude - latitudeSpan / 2, _latitudeLimit),
    _hold(longitude + span / 2, _longitudeLimit),
    _hold(latitude + latitudeSpan / 2, _latitudeLimit),
  ];
}

/// [value] held within [-limit, limit], a `NaN` kept as it is, where Dart's
/// `clamp` would read it as the largest number.
double _hold(double value, double limit) {
  if (value < -limit) return -limit;
  if (value > limit) return limit;
  return value;
}
