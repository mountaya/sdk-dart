import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  test("each drawing is the table's shape for shape and paint for paint", () {
    final table = _table('glyphs.json');
    if (table == null) return markTestSkipped(_absent);
    final drawings = [
      for (final drawing in table['artwork'] as List<Object?>)
        drawing as Map<String, Object?>,
    ];

    expect(GlyphDrawing.artwork.length, drawings.length);
    for (final drawing in drawings) {
      final name = drawing['name'] as String;
      final printed = GlyphDrawing.artwork[name] ?? fail('no drawing `$name`');
      final shapes = [
        for (final shape in drawing['shapes'] as List<Object?>)
          shape as Map<String, Object?>,
      ];

      expectAgrees(printed.viewBox, drawing['viewBox'], reason: name);
      expectAgrees(printed.opacity, drawing['opacity'] ?? 1, reason: name);
      expect(printed.shadow, _shadow(drawing['shadow']), reason: name);
      expect(printed.shapes.length, shapes.length, reason: name);
      for (var index = 0; index < shapes.length; index++) {
        final expected = shapes[index];
        final shape = printed.shapes[index];
        final stroke = expected['stroke'] as Map<String, Object?>?;

        expect(shape.markup, expected['markup'], reason: name);
        expect(shape.fill, _paint(expected['fill']), reason: name);
        expect(shape.stroke, _paint(stroke), reason: name);
        expectAgrees(shape.strokeWidth, stroke?['width'], reason: name);
      }
    }
  });

  test("a drawing's token names a colour of the tokens", () {
    for (final drawing in GlyphDrawing.artwork.values) {
      for (final shape in drawing.shapes) {
        for (final paint in [?shape.fill, ?shape.stroke]) {
          if (paint.token case final token?) {
            expect(ElementTokens.standard.colorNamed(token), isNotNull);
          }
        }
      }
    }
  });
}

DrawingShadow? _shadow(Object? json) {
  if (json == null) return null;
  final shadow = json as Map<String, Object?>;
  return DrawingShadow(
    dx: (shadow['dx'] as num).toDouble(),
    dy: (shadow['dy'] as num).toDouble(),
    blur: (shadow['blur'] as num).toDouble(),
    color: _color(shadow),
  );
}

HexColor _color(Map<String, Object?> json) => HexColor(
  hex: json['hex'] as String,
  opacity: (json['opacity'] as num?)?.toDouble() ?? 1,
);

List<double> _point(Object? json) => [
  for (final value in json as List<Object?>) (value as num).toDouble(),
];

DrawingPaint? _paint(Object? json) {
  if (json == null) return null;
  final paint = json as Map<String, Object?>;
  if (paint['linear'] case final Map<String, Object?> linear) {
    return DrawingPaint.linear(
      DrawingGradient(
        from: _point(linear['from']),
        to: _point(linear['to']),
        stops: [
          for (final stop in linear['stops'] as List<Object?>)
            DrawingGradientStop(
              offset: ((stop as Map<String, Object?>)['offset'] as num)
                  .toDouble(),
              color: _color(stop),
            ),
        ],
      ),
    );
  }
  final opacity = (paint['opacity'] as num?)?.toDouble();
  if (paint['token'] case final String token) {
    return DrawingPaint.token(token: token, opacity: opacity ?? 1);
  }
  return DrawingPaint.color(
    HexColor(hex: paint['hex'] as String, opacity: opacity ?? 1),
  );
}

/// The table `sdk/elements/[file]` of the contract checkout, or `null` where
/// none is found, which a run that requires the checkout refuses.
Map<String, Object?>? _table(String file) {
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    if (ContractCheckout.isRequired) fail('the schemas checkout is absent');
    return null;
  }
  final separator = Platform.pathSeparator;
  final path = '${checkout.sdk}${separator}elements$separator$file';
  return jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
}

/// The reason a test that reads a table is skipped where no checkout is found.
const String _absent = 'the schemas checkout is absent';
