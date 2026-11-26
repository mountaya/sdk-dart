import '../contracts/camera_fit.dart';
import '../contracts/map_exception.dart';
import '../contracts/map_exception_kind.dart';

/// Reads a [fit]'s options before anything is read or drawn
/// (`map.camera.fit-options`): it answers the fit as stated, a member left
/// `null` taking its default.
///
/// It throws a [MapException] of kind [MapExceptionKind.numberRefused] where the
/// ceiling is not a finite number, where the duration is under zero, or
/// where any edge of the padding is not a finite number from 0 up, the
/// ceiling read first, then the duration and the padding; the refusal names
/// the member refused.
CameraFit readCameraFit(CameraFit fit) {
  if (fit.maxZoom case final ceiling? when !ceiling.isFinite) {
    throw const MapException(MapExceptionKind.numberRefused, name: 'maxZoom');
  }
  if (fit.duration case final duration? when duration.isNegative) {
    throw const MapException(MapExceptionKind.numberRefused, name: 'duration');
  }
  if (fit.padding case final padding?) {
    final edges = [padding.top, padding.right, padding.bottom, padding.left];
    if (!edges.every((edge) => edge.isFinite && edge >= 0)) {
      throw const MapException(MapExceptionKind.numberRefused, name: 'padding');
    }
  }
  return fit;
}
