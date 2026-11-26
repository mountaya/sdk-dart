import '../contracts/glyph_set.dart';
import 'waypoint_sprite_id.dart';

/// The glyph a place is marked with in [set]: its own [glyph] where the set
/// draws it, the fallback pin, [waypointFallbackGlyph], where the set cannot
/// draw it or the place names none, and `null`, nothing at all, where the set
/// cannot draw the pin either (`geo.icons.glyph-fallback`).
///
/// A host chooses the set, and a set may hold less than the vocabulary, a
/// licensed one built before an icon was added, so a place is still marked
/// rather than left blank. An amenity's badge falls back to words instead
/// (`badgeFallback`), and a control's glyph to nothing.
String? placeGlyph(String? glyph, GlyphSet set) {
  if (glyph != null && set.markup.containsKey(glyph)) return glyph;
  return set.markup.containsKey(waypointFallbackGlyph)
      ? waypointFallbackGlyph
      : null;
}
