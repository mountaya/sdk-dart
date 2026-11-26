import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// What a marker given no view of its own is drawn as (`map.marker.pin`): a
/// disc of its [diameter] in its [fill], ringed, with a glyph or a dot at its
/// centre.
///
/// The centre is the [glyph] in a square of [centreSize] pixels where the pin
/// carries one, and a dot [centreSize] pixels across where [glyph] is `null`,
/// each in [centreColor]. Every length is in logical pixels.
@immutable
final class MarkerPin {
  /// A pin of the members given.
  const MarkerPin({
    required this.diameter,
    required this.fill,
    required this.ringColor,
    required this.ringWidth,
    required this.glyph,
    required this.centreSize,
    required this.centreColor,
  });

  /// The disc's diameter, its ring included.
  final double diameter;

  /// The disc's colour, the marker's own, or `null` for the map's accent.
  final String? fill;

  /// The colour of the ring around the disc.
  final String ringColor;

  /// The width the ring is stroked at, inside the disc's edge; none is drawn at 0.
  final double ringWidth;

  /// The glyph drawn at the centre, of the glyph set the map draws with, or
  /// `null` for a dot, where the marker names no glyph or the set cannot draw
  /// the one it names.
  final String? glyph;

  /// The side of the glyph's square, or the dot's diameter.
  final double centreSize;

  /// The colour of the glyph or the dot.
  final String centreColor;

  @override
  bool operator ==(Object other) =>
      other is MarkerPin &&
      geoEquals(other.diameter, diameter) &&
      other.fill == fill &&
      other.ringColor == ringColor &&
      geoEquals(other.ringWidth, ringWidth) &&
      other.glyph == glyph &&
      geoEquals(other.centreSize, centreSize) &&
      other.centreColor == centreColor;

  @override
  int get hashCode => Object.hash(
    geoHash(diameter),
    fill,
    ringColor,
    geoHash(ringWidth),
    glyph,
    geoHash(centreSize),
    centreColor,
  );

  @override
  String toString() =>
      'MarkerPin(diameter: $diameter, fill: $fill, ringColor: $ringColor, '
      'ringWidth: $ringWidth, glyph: $glyph, centreSize: $centreSize, '
      'centreColor: $centreColor)';
}
