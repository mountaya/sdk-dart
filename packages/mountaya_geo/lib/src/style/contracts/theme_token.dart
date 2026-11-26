import '../../geodesy/rules/geo_equals.dart';

/// One of the values the elements are drawn with: its value under the light
/// scheme, and its value under the dark scheme where it states one of its own.
///
/// `ElementTokens` holds every token the contract's tokens table names, and a
/// consumer restyles the elements by copying `ElementTokens.standard` with the
/// tokens it changes. Two are equal where both values are, a list compared item
/// by item.
final class ThemeToken<Value> {
  /// Creates the token reading [light], and [dark] under the dark scheme where
  /// it is given.
  const ThemeToken({required this.light, this.dark});

  /// The value under the light scheme, and under the dark one where [dark] is
  /// `null`.
  final Value light;

  /// The value under the dark scheme, or `null` where the token reads [light]
  /// there too.
  final Value? dark;

  @override
  bool operator ==(Object other) =>
      other is ThemeToken<Object?> &&
      geoEquals(other.light, light) &&
      geoEquals(other.dark, dark);

  @override
  int get hashCode => Object.hash(geoHash(light), geoHash(dark));

  @override
  String toString() => 'ThemeToken(light: $light, dark: $dark)';
}
