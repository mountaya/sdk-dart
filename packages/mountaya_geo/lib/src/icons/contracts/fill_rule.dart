/// How a fill reads which parts of a shape are inside it, by the keyword SVG
/// spells it with.
enum FillRule {
  /// The rule that reads a point as inside where the outline winds around it.
  nonZero('nonzero'),

  /// The rule that reads a point as inside where a line from it crosses the
  /// outline an odd number of times.
  evenOdd('evenodd');

  const FillRule(this.id);

  /// The rule as SVG spells it.
  final String id;
}
