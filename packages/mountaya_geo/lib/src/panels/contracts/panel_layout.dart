import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// How a panel the controls open is laid out over a map
/// (`geo.panels.layout`): its [width], or none where it [fills] the width its
/// corner leaves, the [maxHeight] its body scrolls within under a title row
/// that stays, and the [pictureHeight] of a layer card's picture.
///
/// Two are equal where every member is, a number compared as every Geo value
/// compares one.
@immutable
final class PanelLayout {
  /// The layout given.
  const PanelLayout({
    required this.width,
    required this.fills,
    required this.maxHeight,
    required this.pictureHeight,
  });

  /// The panel's width, in logical pixels, or `null` where it [fills].
  final double? width;

  /// Whether the panel fills the width its corner leaves, as it does on a
  /// narrow map.
  final bool fills;

  /// The tallest the panel stands, in logical pixels, never below 0.
  final double maxHeight;

  /// The height of a layer card's picture, in logical pixels.
  final double pictureHeight;

  @override
  bool operator ==(Object other) =>
      other is PanelLayout &&
      geoEquals(other.width, width) &&
      other.fills == fills &&
      geoEquals(other.maxHeight, maxHeight) &&
      geoEquals(other.pictureHeight, pictureHeight);

  @override
  int get hashCode => Object.hash(
    geoHash(width),
    fills,
    geoHash(maxHeight),
    geoHash(pictureHeight),
  );

  @override
  String toString() =>
      'PanelLayout(width: $width, fills: $fills, maxHeight: $maxHeight, '
      'pictureHeight: $pictureHeight)';
}
