import '../../geodesy/rules/geo_equals.dart';
import 'search_pick_camera.dart';

/// The camera move that flies to [center] at [zoom].
final class SearchPickFly extends SearchPickCamera {
  /// A flight to [center] at [zoom].
  const SearchPickFly({required this.center, required this.zoom});

  /// The position the camera flies to, `[longitude, latitude]`.
  final List<double> center;

  /// The zoom it flies to.
  final double zoom;

  @override
  bool operator ==(Object other) =>
      other is SearchPickFly &&
      geoEquals(other.center, center) &&
      geoEquals(other.zoom, zoom);

  @override
  int get hashCode => Object.hash('fly', geoHash(center), geoHash(zoom));

  @override
  String toString() => 'SearchPickFly(center: $center, zoom: $zoom)';
}
