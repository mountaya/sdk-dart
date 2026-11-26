import 'package:meta/meta.dart';

/// The marker sprite an image id names (`map.icons.missing-image`): the glyph
/// it carries and the colour of its disc.
///
/// Two are equal where both are written with the same characters.
@immutable
final class MarkerImage {
  /// The sprite of [glyph] on a disc of [color].
  const MarkerImage(this.glyph, this.color);

  /// The set's name for the glyph the sprite carries.
  final String glyph;

  /// The disc's colour: `#` and the id's six hexadecimal digits, in the case
  /// the id writes them.
  final String color;

  @override
  bool operator ==(Object other) =>
      other is MarkerImage && other.glyph == glyph && other.color == color;

  @override
  int get hashCode => Object.hash(glyph, color);

  @override
  String toString() => 'MarkerImage($glyph, $color)';
}
