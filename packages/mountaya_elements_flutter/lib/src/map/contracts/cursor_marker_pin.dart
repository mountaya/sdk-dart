import 'package:meta/meta.dart';

/// What the marker an element added for its cursor is drawn with
/// (`map.profile.cursor-marker`): its colour, `null` for the map's own accent,
/// and its glyph.
///
/// An element holds it while its marker stands, and `null` where it added none,
/// so it never takes down a marker it did not add.
@immutable
final class CursorMarkerPin {
  /// A pin of [color] carrying [glyph].
  const CursorMarkerPin({required this.color, required this.glyph});

  /// The pin's colour, `null` for the map's own accent.
  final String? color;

  /// The name of the glyph the pin carries.
  final String glyph;

  @override
  bool operator ==(Object other) =>
      other is CursorMarkerPin && other.color == color && other.glyph == glyph;

  @override
  int get hashCode => Object.hash(color, glyph);

  @override
  String toString() => 'CursorMarkerPin($color, $glyph)';
}
