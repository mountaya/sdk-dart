import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One bucket of the ramp a profile's own steepness is painted from
/// (`geo.profile.slope-stretches`): every grade from [from] up to the next
/// bucket's, in degrees, signed, so a descent bucket is negative, painted in
/// [color] and read by [key], a key rather than a word, since a word is the
/// renderer's to write in the reader's language.
///
/// Two are equal where they hold the same number and the same texts, as every
/// Geo value compares.
@immutable
final class SlopeBucket {
  /// The bucket from [from] degrees, read as [key] and painted in [color].
  const SlopeBucket({
    required this.from,
    required this.key,
    required this.color,
  });

  /// The lowest grade the bucket holds, in degrees; the first bucket reaches
  /// down without bound.
  final double from;

  /// The bucket's name, the word a renderer reads it by: `steepAscent`.
  final String key;

  /// The colour the bucket's stretches are painted in.
  final String color;

  @override
  bool operator ==(Object other) =>
      other is SlopeBucket &&
      geoEquals(other.from, from) &&
      other.key == key &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(from), key, color);

  @override
  String toString() => 'SlopeBucket($from, $key, $color)';
}
