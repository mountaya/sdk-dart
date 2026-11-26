import 'dart:math' as math;

import 'canonical_longitudes.dart';
import 'ground_meters_per_pixel.dart';
import 'held_within.dart';

/// [bounds], `[west, south, east, north]` in degrees, written in canonical
/// form (`geo.camera.normalize-bounding-box`).
///
/// Each axis is ordered low to high, so a west edge greater than the east one
/// is a box drawn from its east corner and never one crossing the
/// antimeridian; the west edge is brought within [-180, 180] by whole turns
/// with the east edge following it, past 180 where the box crosses the
/// antimeridian, as `boundsOf` frames one; a box a turn or more wide, or with
/// a longitude at an infinity, is the whole world, `[-180, south, 180,
/// north]`; and each latitude is held within the Web Mercator limit. A box
/// the API answers with its west edge greater than its east one crosses the
/// antimeridian, as RFC 7946 writes it, and is read as
/// `[west, south, east + 360, north]` where it is received
/// (`specificationBounds`), before it is handed here.
///
/// Nothing is refused: a longitude that is `NaN`, or both at one infinity,
/// answers `NaN` for both longitudes, a latitude that is `NaN` answers itself,
/// and a box that is not four numbers answers four `NaN`s.
List<double> normalizeBoundingBox(List<double> bounds) {
  if (bounds.length != 4) {
    return const [double.nan, double.nan, double.nan, double.nan];
  }
  final [first, second, third, fourth] = bounds;
  final longitudes = canonicalLongitudes(
    math.min(first, third),
    math.max(first, third),
  );
  return [
    longitudes[0],
    heldWithin(
      math.min(second, fourth),
      -webMercatorMaxLatitude,
      webMercatorMaxLatitude,
    ),
    longitudes[1],
    heldWithin(
      math.max(second, fourth),
      -webMercatorMaxLatitude,
      webMercatorMaxLatitude,
    ),
  ];
}
