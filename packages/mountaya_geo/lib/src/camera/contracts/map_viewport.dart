import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// Where a map's camera opens: the position it is centred on and how far it is
/// zoomed.
///
/// It faces north.
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares.
@immutable
final class MapViewport {
  /// A viewport centred on [center] at [zoom].
  const MapViewport({required this.center, required this.zoom});

  /// The position the camera is centred on, `[longitude, latitude]` in
  /// degrees, as the wire orders a position.
  final List<double> center;

  /// The zoom, on the scale every map of this SDK reads: 0 shows the whole
  /// world.
  final double zoom;

  @override
  bool operator ==(Object other) =>
      other is MapViewport &&
      geoEquals(other.center, center) &&
      geoEquals(other.zoom, zoom);

  @override
  int get hashCode => Object.hash(geoHash(center), geoHash(zoom));

  @override
  String toString() => 'MapViewport(center: $center, zoom: $zoom)';
}
