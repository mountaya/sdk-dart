import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import '../contracts/camera_fit.dart';

/// A box the engine asked a `ScriptedMapSurface` to frame, in canonical
/// form, and the fit it framed it with.
@immutable
final class ScriptedFrame {
  /// The frame of [bounds] with [fit].
  const ScriptedFrame({required this.bounds, required this.fit});

  /// The box, `[west, south, east, north]`.
  final List<double> bounds;

  /// The fit the box was framed with.
  final CameraFit fit;

  @override
  bool operator ==(Object other) =>
      other is ScriptedFrame &&
      geoEquals(other.bounds, bounds) &&
      other.fit == fit;

  @override
  int get hashCode => Object.hash(geoHash(bounds), fit);

  @override
  String toString() => 'ScriptedFrame($bounds, $fit)';
}
