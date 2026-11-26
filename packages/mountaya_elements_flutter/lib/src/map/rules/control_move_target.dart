import 'package:mountaya_geo/mountaya_geo.dart' show CameraPose, ZoomBounds;

import '../contracts/control_move.dart';

/// Answers where a map control moves [camera] (`map.camera.control-moves`): a
/// zoom step one zoom level in or out from the zoom it stands at, unrounded and
/// held within [window], so a step past an end stops at it; a reset of north
/// the bearing and the pitch turned to 0.
///
/// Each keeps every other member of the camera, which a renderer's own verb may
/// not, one rounding the zoom or keeping the pitch.
CameraPose controlMoveTarget(
  CameraPose camera,
  ZoomBounds window,
  ControlMove move,
) => switch (move) {
  ControlMove.zoomIn => CameraPose(
    center: camera.center,
    zoom: _held(camera.zoom + 1, window),
    pitch: camera.pitch,
    bearing: camera.bearing,
  ),
  ControlMove.zoomOut => CameraPose(
    center: camera.center,
    zoom: _held(camera.zoom - 1, window),
    pitch: camera.pitch,
    bearing: camera.bearing,
  ),
  ControlMove.resetNorth => CameraPose(
    center: camera.center,
    zoom: camera.zoom,
    pitch: 0,
    bearing: 0,
  ),
};

/// [zoom] brought within [window], a zoom that is no number left as it is.
double _held(double zoom, ZoomBounds window) {
  if (zoom > window.maxZoom) return window.maxZoom;
  if (zoom < window.minZoom) return window.minZoom;
  return zoom;
}
