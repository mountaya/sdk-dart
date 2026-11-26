import '../../geodesy/rules/geo_equals.dart';

/// One shape a renderer builds from an icon's markup: its element name,
/// lowercase, and the attributes it keeps, keyed lowercase in the order the
/// markup first writes them, a group's transform folded into its own.
///
/// Two are equal where they hold the same tag and the same attributes,
/// whatever their order.
final class GlyphShape {
  /// Creates the shape [tag] keeping [attributes].
  const GlyphShape({required this.tag, required this.attributes});

  /// The shape's element name, lowercase: `path`, `circle`, `rect` and the
  /// like.
  final String tag;

  /// The attributes the shape keeps, each one of the glyph attributes, keyed
  /// lowercase.
  final Map<String, String> attributes;

  @override
  bool operator ==(Object other) =>
      other is GlyphShape &&
      other.tag == tag &&
      geoEquals(other.attributes, attributes);

  @override
  int get hashCode => Object.hash(tag, geoHash(attributes));

  @override
  String toString() => 'GlyphShape($tag, $attributes)';
}
