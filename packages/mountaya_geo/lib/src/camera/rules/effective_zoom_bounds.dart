import 'dart:math' as math;

import '../contracts/zoom_bounds.dart';

/// The least zoom a map is ever held to, the `effectiveMinZoomFloor`
/// `geo/zoom-bounds.json` declares.
const double _effectiveMinZoomFloor = 3;

/// The headroom a range's ceiling is pulled in by, for the drift pitch and
/// terrain give a camera's effective zoom, the `zoomBuffer`
/// `geo/zoom-bounds.json` declares.
const double _zoomBuffer = 1;

/// The least span kept between the floored minimum and the buffered maximum,
/// the `effectiveZoomMinSpan` `geo/zoom-bounds.json` declares: a renderer
/// refuses a maximum at or under its minimum.
const double _effectiveZoomMinSpan = 1;

/// The zoom range a map's camera is held to for a layer that serves
/// [zoomMin] to [zoomMax] (`geo.camera.zoom-bounds`).
///
/// The minimum is floored at an absolute 3, and the maximum pulled in by a
/// buffer of 1 for the drift pitch and terrain give, never closer to the
/// minimum than a span of 1. The minimum, the end that bounds how far a camera
/// may pull out, keeps its value; it is the maximum that widens a narrow
/// range. Nothing is refused or ordered: a zoom that is `NaN` answers `NaN`.
ZoomBounds effectiveZoomBounds(double zoomMin, double zoomMax) {
  final minZoom = math.max(zoomMin, _effectiveMinZoomFloor);
  return ZoomBounds(
    minZoom: minZoom,
    maxZoom: math.max(zoomMax - _zoomBuffer, minZoom + _effectiveZoomMinSpan),
  );
}
