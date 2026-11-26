import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show CameraPose;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// Where a camera move takes the camera: the members it states, each `null`
/// to keep the camera's own (`map.camera.pose`).
///
/// [center] is `[longitude, latitude]` in degrees, two finite numbers with the
/// latitude from -90 to 90, a longitude past the antimeridian handed on as
/// written, since a renderer reads a longitude a turn away as the same
/// meridian; [zoom], [bearing] and [pitch] are finite numbers. A move is
/// refused before anything moves where a member it states is not one.
///
/// Two are equal where they state the same members, each number as the same
/// number, `NaN` the same as `NaN` and 0 another than -0.
@immutable
final class CameraTarget {
  /// A target stating the members given.
  const CameraTarget({this.center, this.zoom, this.bearing, this.pitch});

  /// The position the camera moves to, or `null` to keep its own.
  final List<double>? center;

  /// The zoom the camera moves to, or `null` to keep its own.
  final double? zoom;

  /// The compass heading the top of the frame turns to, in degrees, or `null`
  /// to keep it.
  final double? bearing;

  /// The tilt the camera turns to, in degrees from looking straight down, or
  /// `null` to keep it.
  final double? pitch;

  /// Returns [camera] with every member this target states in place of its
  /// own.
  @internal
  CameraPose appliedTo(CameraPose camera) => CameraPose(
    center: center ?? camera.center,
    zoom: zoom ?? camera.zoom,
    pitch: pitch ?? camera.pitch,
    bearing: bearing ?? camera.bearing,
  );

  @override
  bool operator ==(Object other) =>
      other is CameraTarget &&
      geoEquals(other.center, center) &&
      geoEquals(other.zoom, zoom) &&
      geoEquals(other.bearing, bearing) &&
      geoEquals(other.pitch, pitch);

  @override
  int get hashCode => Object.hash(
    geoHash(center),
    geoHash(zoom),
    geoHash(bearing),
    geoHash(pitch),
  );

  @override
  String toString() =>
      'CameraTarget(center: $center, zoom: $zoom, bearing: $bearing, '
      'pitch: $pitch)';
}
