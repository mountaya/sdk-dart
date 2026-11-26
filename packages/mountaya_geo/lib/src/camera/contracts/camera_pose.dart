import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One frame of a camera: the position it is centred on, how far it is
/// zoomed, how far it is tilted from looking straight down, and the compass
/// heading the top of the frame faces.
///
/// Two poses are equal where every field holds the same numbers, `NaN` the
/// same as `NaN` and 0 another than -0, as every Geo value compares; no
/// tolerance is applied (`geo.camera.swept-viewports`).
@immutable
final class CameraPose {
  /// A pose centred on [center] at [zoom], [pitch] and [bearing].
  const CameraPose({
    required this.center,
    required this.zoom,
    required this.pitch,
    required this.bearing,
  });

  /// The position the camera is centred on, `[longitude, latitude]` in
  /// degrees, as the wire orders a position.
  final List<double> center;

  /// The zoom, on the scale every map of this SDK reads: 0 shows the whole
  /// world.
  final double zoom;

  /// The tilt from looking straight down, in degrees: 0 looks at the ground
  /// from above.
  final double pitch;

  /// The compass heading the top of the frame faces, in degrees: 0 north and
  /// 90 east.
  final double bearing;

  @override
  bool operator ==(Object other) =>
      other is CameraPose &&
      geoEquals(other.center, center) &&
      geoEquals(other.zoom, zoom) &&
      geoEquals(other.pitch, pitch) &&
      geoEquals(other.bearing, bearing);

  @override
  int get hashCode => Object.hash(
    geoHash(center),
    geoHash(zoom),
    geoHash(pitch),
    geoHash(bearing),
  );

  @override
  String toString() =>
      'CameraPose(center: $center, zoom: $zoom, pitch: $pitch, '
      'bearing: $bearing)';
}
