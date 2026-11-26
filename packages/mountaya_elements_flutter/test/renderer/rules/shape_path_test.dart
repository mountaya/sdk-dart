import 'dart:ui';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/shape_path.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

Rect? _bounds(String tag, Map<String, String> attributes) =>
    shapePath(GlyphShape(tag: tag, attributes: attributes))?.getBounds();

void main() {
  group('shapePath', () {
    test('reads a circle, an ellipse and a rectangle', () {
      expect(
        _bounds('circle', {'cx': '12', 'cy': '12', 'r': '10'}),
        const Rect.fromLTRB(2, 2, 22, 22),
      );
      expect(
        _bounds('ellipse', {'cx': '12', 'cy': '12', 'rx': '4px'}),
        const Rect.fromLTRB(8, 8, 16, 16),
      );
      expect(
        _bounds('rect', {
          'x': '2',
          'y': '3',
          'width': '10',
          'height': '4',
          'rx': '9',
        }),
        const Rect.fromLTRB(2, 3, 12, 7),
      );
    });

    test('draws nothing for a shape of no size', () {
      expect(_bounds('circle', {'r': '0'}), isNull);
      expect(_bounds('rect', {'width': '4'}), isNull);
      expect(_bounds('polygon', {'points': ''}), isNull);
      expect(_bounds('use', const {}), isNull);
    });

    test('reads path data, relative and repeated', () {
      expect(
        _bounds('path', {'d': 'M2 2h10v-.5e1L2 2zm0 4 l1,1'}),
        const Rect.fromLTRB(2, -3, 12, 7),
      );
    });

    test('reads numbers written with nothing between them', () {
      expect(
        _bounds('path', {'d': 'M1-1.5.5 2+3e0 4'}),
        const Rect.fromLTRB(0.5, -1.5, 3, 4),
      );
    });

    test('draws a path up to its first error', () {
      expect(
        _bounds('path', {'d': 'M0 0L10 10L20'}),
        const Rect.fromLTRB(0, 0, 10, 10),
      );
      expect(_bounds('path', {'d': 'L10 10'}), Rect.zero);
    });

    test('draws an arc within its ends', () {
      final bounds = _bounds('path', {'d': 'M0 10a10 10 0 0 1 20 0'});
      expect(bounds?.left, closeTo(0, 1e-9));
      expect(bounds?.right, closeTo(20, 1e-9));
      expect(bounds?.top, closeTo(0, 1e-6));
    });
  });

  group('svgTransform', () {
    test('an empty list and a list in error are no transform', () {
      expect(svgTransform(''), isNull);
      expect(svgTransform('translate(1 2) wobble(3)'), isNull);
      expect(svgTransform('rotate(90 1)'), isNull);
    });

    test('applies the last transform first', () {
      final matrix = svgTransform('translate(10, 0) scale(2)');
      expect(matrix, isNotNull);
      final moved = (Path()..addRect(const Rect.fromLTWH(0, 0, 1, 1)))
          .transform(matrix ?? Float64List(16))
          .getBounds();
      expect(moved, const Rect.fromLTRB(10, 0, 12, 2));
    });

    test('rotates about a centre it states', () {
      final matrix = svgTransform('rotate(180 5 5)');
      final moved = (Path()..addRect(const Rect.fromLTWH(0, 0, 1, 1)))
          .transform(matrix ?? Float64List(16))
          .getBounds();
      expect(moved.left, closeTo(9, 1e-9));
      expect(moved.top, closeTo(9, 1e-9));
    });
  });
}
