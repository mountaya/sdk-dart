import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/token_color.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  test('a hex colour paints at its opacity', () {
    expect(hexColor(const HexColor(hex: '#ff8000')), const Color(0xffff8000));
    expect(
      hexColor(const HexColor(hex: '#000000', opacity: 0.5)),
      const Color(0x80000000),
    );
  });

  test('a hex that is no #rrggbb is refused', () {
    expect(() => hexColor(const HexColor(hex: 'red')), throwsFormatException);
  });
}
