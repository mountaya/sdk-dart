/// The colour a segment is drawn in when it carries none of its own, a neutral
/// grey.
///
/// It is a hex colour rather than a theme's token, since a renderer's paint
/// takes the colour itself.
const String defaultSegmentColor = '#868e96';

/// The palette a segment's colour is read from where its caller names none:
/// twelve hues stepping once around the wheel (red, pink, grape, violet,
/// indigo, blue, cyan, teal, green, lime, yellow, orange), so two neighbouring
/// positions are easy to tell apart on a map.
const List<String> livelyPalette = [
  '#fa5252',
  '#e64980',
  '#be4bdb',
  '#7950f2',
  '#4c6ef5',
  '#228be6',
  '#15aabf',
  '#12b886',
  '#40c057',
  '#82c91e',
  '#fab005',
  '#fd7e14',
];

/// The colour of [palette] a segment at the 0-based [position] is drawn in, the
/// palette wrapped (`geo.style.segment-colors`).
///
/// A position past the end reads on from the first colour, and one before the
/// first reads back from the last, so 12 is the first colour of the twelve of
/// [livelyPalette] and -1 its last. A fraction reads the position it is past,
/// so 2.7 reads 2 and -0.5 reads -1, and a number that is none, `NaN` or an
/// infinity, reads the first colour. A palette that lists no colour reads as
/// [livelyPalette], so the answer is always a colour of the palette read.
///
/// The position is wrapped as the number it is, so a position past the range
/// of an `int` wraps as exactly as one within it.
String segmentColorAt(num position, {List<String> palette = livelyPalette}) {
  final listed = palette.isEmpty ? livelyPalette : palette;
  if (position is int) return listed[position % listed.length];
  final index = position.isFinite ? position.floorToDouble() : 0.0;
  return listed[(index % listed.length).toInt()];
}
