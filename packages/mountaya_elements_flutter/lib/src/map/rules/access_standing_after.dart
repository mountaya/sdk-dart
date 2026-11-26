import '../contracts/access_answer.dart';
import '../contracts/standing_refusals.dart';

/// Answers the refusals of access that stand once a map hears one more
/// [answer] over those [standing], and whether that answer ended the last of
/// them, which is what is told (`map.events.access-standing`).
///
/// A refusal stands for its source until a tile of that source loads, and one
/// naming no source, of a style, a sprite, a glyph or the layers catalogue,
/// until the next style loads; each answer also ends the refusal of every
/// source the style no longer holds, [holdsSource] read as the answer
/// arrives, so a source that left the style takes its refusal with it. A
/// refusal adds its source, once, to those standing. An answer while nothing
/// stands ends nothing, so the end is told once, and again only after a later
/// refusal has ended in turn.
(StandingRefusals, bool) accessStandingAfter(
  StandingRefusals standing,
  AccessAnswer answer,
  bool Function(String source) holdsSource,
) {
  if (answer.isRefusal) {
    final source = answer.source;
    if (source == null) {
      return (
        StandingRefusals(sources: standing.sources, unsourced: true),
        false,
      );
    }
    if (standing.sources.contains(source)) return (standing, false);
    return (
      StandingRefusals(
        sources: [...standing.sources, source],
        unsourced: standing.unsourced,
      ),
      false,
    );
  }
  if (standing.isEmpty) return (standing, false);
  final after = answer.isTile
      ? StandingRefusals(
          sources: [
            for (final source in standing.sources)
              if (source != answer.source && holdsSource(source)) source,
          ],
          unsourced: standing.unsourced,
        )
      : StandingRefusals(
          sources: [
            for (final source in standing.sources)
              if (holdsSource(source)) source,
          ],
        );
  return (after, after.isEmpty);
}
