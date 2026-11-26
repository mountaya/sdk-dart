import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// One end of a zoom window a call states (`map.camera.zoom-window`): kept as
/// the map holds it, released back to the renderer's own, its floor for the
/// least zoom and its default ceiling for the greatest, or moved to a zoom.
///
/// ```dart
/// map.setZoomBounds(min: const ZoomLimit.zoom(8), max: const ZoomLimit.zoom(12));
/// map.setZoomBounds(max: ZoomLimit.released);
/// ```
///
/// Two are equal where they are of one kind, a zoom as the same number.
@immutable
final class ZoomLimit {
  const ZoomLimit._(this._kind, this.zoom);

  /// A limit moved to [zoom], a finite number.
  const ZoomLimit.zoom(double zoom) : this._(2, zoom);

  /// A limit left where the map holds it.
  static const ZoomLimit kept = ZoomLimit._(0, null);

  /// A limit moved back to the renderer's own: the floor under which it draws
  /// nothing, or the ceiling it builds a map with.
  static const ZoomLimit released = ZoomLimit._(1, null);

  final int _kind;

  /// The zoom the limit moves to, or `null` for a limit kept or released.
  final double? zoom;

  /// Whether the limit is kept where the map holds it.
  @internal
  bool get isKept => _kind == 0;

  /// Whether the limit goes back to the renderer's own.
  @internal
  bool get isReleased => _kind == 1;

  @override
  bool operator ==(Object other) =>
      other is ZoomLimit && other._kind == _kind && geoEquals(other.zoom, zoom);

  @override
  int get hashCode => Object.hash(_kind, geoHash(zoom));

  @override
  String toString() => switch (_kind) {
    0 => 'ZoomLimit.kept',
    1 => 'ZoomLimit.released',
    _ => 'ZoomLimit.zoom($zoom)',
  };
}
