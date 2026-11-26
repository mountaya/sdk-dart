import 'package:characters/characters.dart';

import '../contracts/badge_surface.dart';

/// The text written in an amenity's badge on [surface] where the installed set
/// cannot draw its glyph (`geo.icons.glyph-fallback`): the amenity's [name], in
/// the reader's language, in a table's cell, that name's first letter in
/// capitals in a profile's stack, and `null`, nothing, beside a label of its
/// own, which says it already.
///
/// A badge stands for a service the itinerary carries, so a set with no
/// `amenity-` glyphs never leaves it empty. The first letter is the first
/// character a reader sees, an extended grapheme cluster as
/// `package:characters` segments it, never the first code point or code unit:
/// a letter written with a combining accent keeps its accent, and an emoji is
/// never cut in half. It is written in capitals by Dart's own case mapping,
/// which reads no locale; a name with no character answers the empty text.
String? badgeFallback(String name, BadgeSurface surface) => switch (surface) {
  BadgeSurface.cell => name,
  BadgeSurface.stack => name.characters.take(1).toString().toUpperCase(),
  BadgeSurface.labelled => null,
};
