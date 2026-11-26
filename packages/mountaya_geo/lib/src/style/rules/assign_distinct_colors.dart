import 'ascii_lowercase.dart';
import 'segment_color_at.dart';

/// [count] colours of [palette] for a batch shown side by side, such as a set
/// of suggested itineraries, each another than every colour [reserved] names,
/// and spread as widely around the wheel as the colours left allow
/// (`geo.style.segment-colors`).
///
/// The colours left are the palette's, in its order, but those [reserved]
/// names, compared without regard to the case of their letters; where none is
/// left, the whole palette. The answer takes every `stride`-th of them, the
/// stride the colours left over [count] rounded down and at least one, and
/// wraps past the last: over the twelve of [livelyPalette], three are the
/// first, the fifth and the ninth. It is deterministic, so a batch regenerated
/// with some of its colours kept assigns the others the same way every time.
///
/// Exactly [count] colours, repeating once the colours left are spent; none for
/// a count under one. A palette that lists no colour reads as [livelyPalette].
List<String> assignDistinctColors(
  int count,
  List<String> reserved, {
  List<String> palette = livelyPalette,
}) {
  if (count <= 0) return const [];
  final listed = palette.isEmpty ? livelyPalette : palette;
  final taken = {for (final color in reserved) asciiLowercase(color)};
  final left = [
    for (final color in listed)
      if (!taken.contains(asciiLowercase(color))) color,
  ];
  final pool = left.isEmpty ? listed : left;
  final stride = pool.length ~/ count < 1 ? 1 : pool.length ~/ count;
  return [
    for (var slot = 0; slot < count; slot++)
      pool[(slot * stride) % pool.length],
  ];
}
