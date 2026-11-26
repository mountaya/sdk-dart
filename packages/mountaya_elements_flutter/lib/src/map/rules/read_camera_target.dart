import '../contracts/camera_target.dart';
import '../contracts/map_exception.dart';
import '../contracts/map_exception_kind.dart';

/// Reads a camera move's [target] before anything moves (`map.camera.pose`):
/// it answers the target as stated, each member it leaves `null` kept where
/// the camera has it, and a centre past the antimeridian handed on as
/// written, since a renderer reads a longitude a turn away as the same
/// meridian.
///
/// It throws a [MapException] of kind [MapExceptionKind.positionRefused] where the
/// centre is not two finite numbers with the latitude from -90 to 90, an
/// altitude beside them included, and of kind [MapExceptionKind.numberRefused]
/// where the zoom, the bearing or the pitch is not a finite number, the
/// centre read first, then the zoom, the bearing and the pitch; the refusal
/// names the member refused.
CameraTarget readCameraTarget(CameraTarget target) {
  if (target.center case final center?) {
    if (center case [
      final longitude,
      final latitude,
    ] when longitude.isFinite && latitude.isFinite && latitude.abs() <= 90) {
      // A centre a map draws.
    } else {
      throw const MapException(
        MapExceptionKind.positionRefused,
        name: 'center',
      );
    }
  }
  for (final (member, value) in [
    ('zoom', target.zoom),
    ('bearing', target.bearing),
    ('pitch', target.pitch),
  ]) {
    if (value != null && !value.isFinite) {
      throw MapException(MapExceptionKind.numberRefused, name: member);
    }
  }
  return target;
}
