import 'package:meta/meta.dart';

import '../../generated/control_glyph_set.dart';
import '../../generated/marker_glyph_set.dart';
import '../../geodesy/rules/geo_equals.dart';
import 'glyph_set_paint.dart';

/// A set of glyphs drawn alike: its name, the markup of each glyph, by the
/// glyph's name, and the paint, the box and the stroke width every one of them
/// is drawn at.
///
/// [marker] and [control] are the sets the contract's glyph table holds, the
/// marker set drawing every waypoint icon, amenity badge, restricted-stretch
/// kind and point of interest, and the control set every role a control draws,
/// both stroked 2 units wide in a 24-unit box (`geo.icons.bundled-sets`). A
/// host draws a set of its own, a licensed one, by building it from its markup
/// with [of], alone or chained over a bundled set with [chaining]. A glyph's
/// markup is read into shapes by `parseGlyph`, and each shape is painted as
/// `glyphPaint` answers.
///
/// Every set can be drawn: each builder refuses, by answering `null`, what a
/// renderer could not draw, so a set fails where it is declared and never as a
/// blank marker on a map. Two sets are equal where their names are and they
/// hold the same markup, drawn alike.
final class GlyphSet {
  /// Creates a set the caller already knows can be drawn, as the printed sets
  /// are; a host builds one through [of].
  @internal
  const GlyphSet.drawable({
    required this.name,
    required this.paint,
    required this.strokeWidth,
    required this.viewBox,
    required this.markup,
  });

  /// The glyph table's marker set: every waypoint icon, amenity badge,
  /// restricted-stretch kind and point of interest.
  static const GlyphSet marker = markerGlyphSet;

  /// The glyph table's control set, whole: every role a control draws.
  static const GlyphSet control = controlGlyphSet;

  /// The name the set is known by, never empty: a chain's is the names of its
  /// sets joined by `+`.
  final String name;

  /// How every glyph of the set is drawn.
  final GlyphSetPaint paint;

  /// The width a stroke set draws its glyphs at, and a fill set strokes a
  /// shape that asks for a stroke of its own at, in the units of its box.
  final double strokeWidth;

  /// The side of the square box every glyph is drawn in.
  final double viewBox;

  /// Each glyph's markup, by the glyph's name: the set holds a glyph where it
  /// is a key.
  final Map<String, String> markup;

  /// The set named [name], drawn in [paint] at [strokeWidth] in a box of
  /// [viewBox], holding [markup], or `null` where it cannot be drawn
  /// (`geo.icons.glyph-set`).
  ///
  /// A set that states no width is drawn at 2 and one that states no box in a
  /// box of 24, under either paint. It is refused where its name is empty, its
  /// box is no finite number above 0, or its width is no finite number, or is
  /// 0 or less for a stroke set, which a stroke of no width draws nothing for,
  /// or below 0 for a fill set, which reads its width only for a shape that
  /// asks for a stroke of its own. The set keeps a copy of [markup], so a map
  /// the host changes later changes no set.
  static GlyphSet? of(
    String name,
    GlyphSetPaint paint, {
    double strokeWidth = 2,
    double viewBox = 24,
    required Map<String, String> markup,
  }) {
    final width = switch (paint) {
      GlyphSetPaint.stroke => strokeWidth > 0,
      GlyphSetPaint.fill => strokeWidth >= 0,
    };
    final drawable =
        name.isNotEmpty &&
        viewBox.isFinite &&
        viewBox > 0 &&
        strokeWidth.isFinite &&
        width;
    if (!drawable) return null;
    return GlyphSet.drawable(
      name: name,
      paint: paint,
      strokeWidth: strokeWidth,
      viewBox: viewBox,
      markup: Map.unmodifiable(markup),
    );
  }

  /// The chain of [sets], which answers each glyph from the first set that
  /// holds it and holds every glyph any set holds, all drawn in the first set's
  /// paint, box and width, or `null` where the chain cannot be drawn alike
  /// (`geo.icons.glyph-set-chain`).
  ///
  /// Its name is the names of its sets joined by `+`, and it chains further as
  /// a set does. It is refused where it chains no set, and where a later set
  /// differs from the first in paint or in box, or in width where the first
  /// strokes: a glyph drawn on another grid or for another weight would be
  /// drawn wrong, and a fill set's width is never compared.
  static GlyphSet? chaining(List<GlyphSet> sets) {
    if (sets.isEmpty) return null;
    final first = sets.first;
    final alike = sets.every(
      (set) =>
          set.paint == first.paint &&
          set.viewBox == first.viewBox &&
          (first.paint == GlyphSetPaint.fill ||
              set.strokeWidth == first.strokeWidth),
    );
    if (!alike) return null;
    final markup = <String, String>{};
    for (final set in sets) {
      for (final MapEntry(:key, :value) in set.markup.entries) {
        markup.putIfAbsent(key, () => value);
      }
    }
    return GlyphSet.drawable(
      name: [for (final set in sets) set.name].join('+'),
      paint: first.paint,
      strokeWidth: first.strokeWidth,
      viewBox: first.viewBox,
      markup: Map.unmodifiable(markup),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlyphSet &&
      other.name == name &&
      other.paint == paint &&
      geoEquals(other.strokeWidth, strokeWidth) &&
      geoEquals(other.viewBox, viewBox) &&
      geoEquals(other.markup, markup);

  @override
  int get hashCode => Object.hash(
    name,
    paint,
    geoHash(strokeWidth),
    geoHash(viewBox),
    geoHash(markup),
  );

  @override
  String toString() =>
      'GlyphSet($name, paint: ${paint.name}, strokeWidth: $strokeWidth, '
      'viewBox: $viewBox, ${markup.length} glyphs)';
}
