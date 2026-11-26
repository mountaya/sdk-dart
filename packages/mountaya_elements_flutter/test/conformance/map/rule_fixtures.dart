import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

/// The markup each held glyph stands for: a placeholder no rule reads.
const String placeholderGlyph = '<path d="M0 0h1"/>';

/// Holds every constant the case's fixture declares to [stated], the value the
/// rule states for it, a number as the same number and every other value
/// exactly; [inputs] names the constants the cases read as their input, held to
/// nothing.
///
/// A constant declared and not stated fails, and so does one stated the fixture
/// no longer declares.
void holdConstants(
  FixtureCase c,
  Map<String, Object?> stated, {
  Set<String> inputs = const {},
}) {
  final declared = {
    for (final entry in (c.fixture.constants ?? const {}).entries)
      if (!inputs.contains(entry.key)) entry.key: entry.value,
  };
  expectAgrees(stated, declared, reason: 'the constants the rule states');
}

/// The strings [json] holds, failing with a sentence on any other value.
List<String> texts(Object? json, String what) {
  if (json is! List<Object?>) fail('$what is not a list');
  return [
    for (final item in json)
      if (item is String) item else fail('$what holds a value that is no text'),
  ];
}

/// A glyph set named `held`, drawn in [paint], holding [glyphs] and no other,
/// each a placeholder no rule reads.
GlyphSet heldSet(
  List<String> glyphs, {
  GlyphSetPaint paint = GlyphSetPaint.stroke,
  double strokeWidth = 2,
  double viewBox = 24,
}) {
  final set = GlyphSet.of(
    'held',
    paint,
    strokeWidth: strokeWidth,
    viewBox: viewBox,
    markup: {for (final glyph in glyphs) glyph: placeholderGlyph},
  );
  if (set == null) fail('the case\'s glyph set is refused');
  return set;
}

/// The paint a case's [patch] resolves to: [MapPaint.standard] with each
/// member of its itinerary it states set on a copy through the paint's own
/// `copyWith`, as a consumer restyles a map, a member written null left as
/// shipped, and a member the paint holds no place for failing the case.
MapPaint patchedPaint(Object? patch) {
  final paint = MapPaint.standard;
  if (patch == null) return paint;
  if (patch is! Map<String, Object?>) fail('a patch is not an object');
  var itinerary = paint.itinerary;
  for (final MapEntry(:key, :value) in patch.entries) {
    if (value == null) continue;
    if (key != 'itinerary') fail('a patch here sets the itinerary alone');
    if (value is! Map<String, Object?>) fail('`itinerary` is not an object');
    for (final MapEntry(key: member, value: written) in value.entries) {
      switch ((member, written)) {
        case (_, null):
          continue;
        case ('casingColor', final String color):
          itinerary = itinerary.copyWith(casingColor: color);
        case ('casingOpacity', final num opacity):
          itinerary = itinerary.copyWith(casingOpacity: opacity.toDouble());
        case ('casingWidthStops', final List<Object?> stops):
          itinerary = itinerary.copyWith(casingWidthStops: _numbers(stops));
        case ('dashArray', final List<Object?> dashes):
          itinerary = itinerary.copyWith(dashArray: _numbers(dashes));
        case ('dashedOpacity', final num opacity):
          itinerary = itinerary.copyWith(dashedOpacity: opacity.toDouble());
        case ('lineWidthStops', final List<Object?> stops):
          itinerary = itinerary.copyWith(lineWidthStops: _numbers(stops));
        default:
          fail('an itinerary\'s paint holds no member `$member` of that shape');
      }
    }
  }
  return paint.copyWith(itinerary: itinerary);
}

List<double> _numbers(List<Object?> json) => [
  for (final item in json)
    if (item is num) item.toDouble() else fail('a list holds no number'),
];
