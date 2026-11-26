import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A tap on a map: the place tapped, the point of the view it fell at, and
/// the marker tapped, where it was one (`map.events.pointer`).
///
/// Two are equal where every member is the same, a number compared as every
/// Geo value is.
@immutable
final class MapTap {
  /// A tap at [position], which fell at [point] of the view.
  const MapTap({required this.position, required this.point, this.marker});

  /// The place tapped, `[longitude, latitude]`, its longitude brought within
  /// [-180, 180] only where the renderer read it past that range.
  final List<double> position;

  /// Where the tap fell in the view, `[x, y]` in logical pixels from its top
  /// left corner.
  final List<double> point;

  /// The id of the marker tapped, or `null` where the tap fell on the map
  /// itself.
  final String? marker;

  @override
  bool operator ==(Object other) =>
      other is MapTap &&
      geoEquals(other.position, position) &&
      geoEquals(other.point, point) &&
      other.marker == marker;

  @override
  int get hashCode => Object.hash(geoHash(position), geoHash(point), marker);

  @override
  String toString() => 'MapTap($position, point: $point, marker: $marker)';
}
