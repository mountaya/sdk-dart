import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The disc a marker sprite's glyph stands on (`map.icons.marker-sprite`).
///
/// Every length is in the image's logical pixels. Two are equal where every
/// member is the same, each number as the same number and each colour by its
/// characters.
@immutable
final class MarkerSpriteDisc {
  /// A disc at [center] of [radius], filled with [fill] under a border of
  /// [borderColor] and [borderWidth].
  const MarkerSpriteDisc({
    required this.center,
    required this.radius,
    required this.fill,
    required this.borderColor,
    required this.borderWidth,
  });

  /// The disc's centre, `[x, y]` from the image's top left corner.
  final List<double> center;

  /// The disc's radius, to the middle of its border.
  final double radius;

  /// The feature's colour, as given, which the disc is filled with.
  final String fill;

  /// The colour of the border drawn around the disc, centred on its edge.
  final String borderColor;

  /// The width the border is stroked at, centred on the disc's edge.
  final double borderWidth;

  @override
  bool operator ==(Object other) =>
      other is MarkerSpriteDisc &&
      geoEquals(other.center, center) &&
      geoEquals(other.radius, radius) &&
      other.fill == fill &&
      other.borderColor == borderColor &&
      geoEquals(other.borderWidth, borderWidth);

  @override
  int get hashCode => Object.hash(
    geoHash(center),
    geoHash(radius),
    fill,
    borderColor,
    geoHash(borderWidth),
  );

  @override
  String toString() =>
      'MarkerSpriteDisc(center: $center, radius: $radius, fill: $fill, '
      'borderColor: $borderColor, borderWidth: $borderWidth)';
}
