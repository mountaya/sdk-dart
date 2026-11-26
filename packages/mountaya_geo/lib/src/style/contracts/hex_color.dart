import '../../geodesy/rules/geo_equals.dart';

/// A colour as the contract's tables write one: its red, green and blue as six
/// hexadecimal digits, `#rrggbb`, and its opacity, 1 where it is opaque.
///
/// It names no platform's colour type, so it builds and compares on every
/// target; a renderer reads it into its own where it draws. Two are equal where
/// both parts are, the opacity compared as every Geo value compares a number.
final class HexColor {
  /// Creates the colour [hex] at [opacity].
  const HexColor({required this.hex, this.opacity = 1});

  /// The colour's red, green and blue, `#rrggbb`, as the table writes them.
  final String hex;

  /// How opaque the colour is, from 0 to 1.
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is HexColor &&
      other.hex == hex &&
      geoEquals(other.opacity, opacity);

  @override
  int get hashCode => Object.hash(hex, geoHash(opacity));

  @override
  String toString() => 'HexColor(hex: $hex, opacity: $opacity)';
}
