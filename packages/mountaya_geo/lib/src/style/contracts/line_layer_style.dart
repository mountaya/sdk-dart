import '../../geodesy/rules/geo_equals.dart';

/// How a map's `line` layer draws, as MapLibre's style document writes it: its
/// [layout] and [paint] properties under their style names, `line-cap` and
/// `line-color`.
///
/// The layer's id, its source, the source layer it draws and its filter are its
/// caller's, so one style draws in any layer that names them. Two are equal
/// where they hold the same properties, a JSON value compared member by member.
final class LineLayerStyle {
  /// Creates the style of [layout] and [paint] properties.
  const LineLayerStyle({required this.layout, required this.paint});

  /// The layer's layout properties, by their style names.
  final Map<String, Object?> layout;

  /// The layer's paint properties, by their style names.
  final Map<String, Object?> paint;

  @override
  bool operator ==(Object other) =>
      other is LineLayerStyle &&
      geoEquals(other.layout, layout) &&
      geoEquals(other.paint, paint);

  @override
  int get hashCode => Object.hash(geoHash(layout), geoHash(paint));

  @override
  String toString() => 'LineLayerStyle(layout: $layout, paint: $paint)';
}
