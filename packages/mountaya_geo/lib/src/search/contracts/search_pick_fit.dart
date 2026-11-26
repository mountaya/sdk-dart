import '../../geodesy/rules/geo_equals.dart';
import 'search_pick_camera.dart';

/// The camera move that frames [bounds] whole (`geo.camera.fit`).
final class SearchPickFit extends SearchPickCamera {
  /// A move framing [bounds].
  const SearchPickFit(this.bounds);

  /// The box framed, `[west, south, east, north]`, written as the result states
  /// it, its west edge east of its east one where it crosses the antimeridian.
  final List<double> bounds;

  @override
  bool operator ==(Object other) =>
      other is SearchPickFit && geoEquals(other.bounds, bounds);

  @override
  int get hashCode => Object.hash('fit', geoHash(bounds));

  @override
  String toString() => 'SearchPickFit(bounds: $bounds)';
}
