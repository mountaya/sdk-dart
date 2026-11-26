import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The zoom range a map's camera is held to: the least and the greatest zoom
/// it may take, as a renderer's minimum and maximum zoom take them.
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares.
@immutable
final class ZoomBounds {
  /// A range from [minZoom] to [maxZoom].
  const ZoomBounds({required this.minZoom, required this.maxZoom});

  /// The least zoom, the farthest the camera may pull out.
  final double minZoom;

  /// The greatest zoom, the closest the camera may come in.
  final double maxZoom;

  @override
  bool operator ==(Object other) =>
      other is ZoomBounds &&
      geoEquals(other.minZoom, minZoom) &&
      geoEquals(other.maxZoom, maxZoom);

  @override
  int get hashCode => Object.hash(geoHash(minZoom), geoHash(maxZoom));

  @override
  String toString() => 'ZoomBounds(minZoom: $minZoom, maxZoom: $maxZoom)';
}
