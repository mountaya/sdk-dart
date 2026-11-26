import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/marker_sprite.dart';
import 'package:mountaya_elements_flutter/src/map/rules/describe_marker_sprite.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/paint_marker_sprite.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const String _glyph = 'camping';

final class _Sprite extends CustomPainter {
  const _Sprite(this.sprite);

  final MarkerSprite sprite;

  @override
  void paint(Canvas canvas, Size size) =>
      paintMarkerSprite(canvas, sprite, _glyph, GlyphSet.marker);

  @override
  bool shouldRepaint(_Sprite oldDelegate) => oldDelegate.sprite != sprite;
}

Future<RenderObject> _painted(WidgetTester tester, String color) async {
  final sprite = describeMarkerSprite(_glyph, color, GlyphSet.marker);
  if (sprite == null) fail('the marker set draws no `$_glyph`');
  await tester.pumpWidget(
    Center(
      child: CustomPaint(size: const Size(48, 48), painter: _Sprite(sprite)),
    ),
  );
  return tester.renderObject(find.byType(CustomPaint).last);
}

void main() {
  testWidgets('a sprite fills its disc in the feature\'s colour under its '
      'border', (tester) async {
    expect(
      await _painted(tester, '#1c7ed6'),
      paints
        ..circle(color: const Color(0xff1c7ed6), radius: 21)
        ..circle(style: PaintingStyle.stroke, strokeWidth: 3, radius: 21),
    );
  });

  testWidgets('a colour that is no #rrggbb fills no disc, the border and the '
      'glyph drawn all the same', (tester) async {
    final painted = await _painted(tester, 'crimson');
    expect(
      painted,
      paints..circle(style: PaintingStyle.stroke, strokeWidth: 3, radius: 21),
    );
    expect(painted, paintsExactlyCountTimes(#drawCircle, 1));
    expect(painted, paints..path());
  });
}
