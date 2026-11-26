import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/marker_pin.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/paint_marker_pin.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const Color _accent = Color(0xff1c7ed6);

final class _Pin extends CustomPainter {
  const _Pin(this.pin);

  final MarkerPin pin;

  @override
  void paint(Canvas canvas, Size size) =>
      paintMarkerPin(canvas, pin, _accent, GlyphSet.marker);

  @override
  bool shouldRepaint(_Pin oldDelegate) => oldDelegate.pin != pin;
}

MarkerPin _pin(String? fill) => MarkerPin(
  diameter: 28,
  fill: fill,
  ringColor: '#ffffff',
  ringWidth: 2,
  glyph: null,
  centreSize: 8,
  centreColor: '#ffffff',
);

Future<void> _paint(WidgetTester tester, MarkerPin pin) => tester.pumpWidget(
  Center(
    child: CustomPaint(size: const Size(28, 28), painter: _Pin(pin)),
  ),
);

RenderObject _painted(WidgetTester tester) =>
    tester.renderObject(find.byType(CustomPaint).last);

void main() {
  testWidgets('a pin naming no colour draws its disc in the accent', (
    tester,
  ) async {
    await _paint(tester, _pin(null));
    expect(
      _painted(tester),
      paints
        ..circle(color: _accent, radius: 14)
        ..circle(style: PaintingStyle.stroke, strokeWidth: 2, radius: 13)
        ..circle(color: const Color(0xffffffff), radius: 4),
    );
  });

  testWidgets('a pin in its own colour draws its disc in it', (tester) async {
    await _paint(tester, _pin('#e64980'));
    expect(
      _painted(tester),
      paints..circle(color: const Color(0xffe64980), radius: 14),
    );
  });

  testWidgets('a colour that does not parse draws no disc, the ring kept', (
    tester,
  ) async {
    await _paint(tester, _pin('crimson'));
    expect(
      _painted(tester),
      paints
        ..circle(style: PaintingStyle.stroke, strokeWidth: 2, radius: 13)
        ..circle(color: const Color(0xffffffff), radius: 4),
    );
    expect(_painted(tester), paintsExactlyCountTimes(#drawCircle, 2));
  });
}
