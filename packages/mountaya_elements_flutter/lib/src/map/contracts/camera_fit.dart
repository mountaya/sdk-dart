import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show PixelPadding;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// How a camera frames a box (`map.camera.fit-options`): the inset kept clear
/// between the box and each edge of the canvas, the zoom it lands at at most,
/// and how long it eases there, each `null` for the default.
///
/// `CameraFit()`, stating nothing, frames with no padding under the zoom
/// window's ceiling at the renderer's own pace, and a fit stating members
/// frames with those and no other. A padding or a duration that is not a
/// finite number from 0 up, and a ceiling that is not finite, are refused
/// before anything is read or drawn. Where the fit lands is the contract's
/// own fit, which this SDK computes rather than asking its renderer.
@immutable
final class CameraFit {
  /// A fit stating the members given.
  const CameraFit({this.padding, this.maxZoom, this.duration});

  /// The inset kept clear between the box and each edge of the canvas, in
  /// logical pixels, or `null` for none.
  final PixelPadding? padding;

  /// The highest zoom the fit lands at, or `null` for the zoom window's
  /// ceiling.
  final double? maxZoom;

  /// How long the camera eases to the fit, or `null` for the renderer's own
  /// pace.
  ///
  /// A duration is refused under zero.
  final Duration? duration;

  @override
  bool operator ==(Object other) =>
      other is CameraFit &&
      other.padding == padding &&
      geoEquals(other.maxZoom, maxZoom) &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(padding, geoHash(maxZoom), duration);

  @override
  String toString() =>
      'CameraFit(padding: $padding, maxZoom: $maxZoom, duration: $duration)';
}
