import '../contracts/zoom_step.dart';
import '../contracts/zoom_window_end.dart';

/// The zoom controls disabled where a camera stands at [end] of its window
/// (`geo.camera.zoom-limit-reached`): zoom in at the ceiling, zoom out at the
/// floor, both in a window of one zoom and none inside it.
///
/// A control is disabled there whoever answers its press, the map or a
/// handler of the host's that takes the press over, since either would move
/// the camera nowhere.
List<ZoomStep> zoomControlsDisabled(ZoomWindowEnd end) => switch (end) {
  ZoomWindowEnd.none => const [],
  ZoomWindowEnd.floor => const [ZoomStep.zoomOut],
  ZoomWindowEnd.ceiling => const [ZoomStep.zoomIn],
  ZoomWindowEnd.both => const [ZoomStep.zoomIn, ZoomStep.zoomOut],
};
