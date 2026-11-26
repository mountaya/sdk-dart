import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/glyph.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  testWidgets('a glyph the set holds takes its size', (tester) async {
    await tester.pumpWidget(
      const Center(child: Glyph(name: 'check', size: 20)),
    );
    expect(tester.getSize(find.byType(Glyph)), const Size(20, 20));
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('a glyph the set does not hold takes no room', (tester) async {
    await tester.pumpWidget(
      const Center(child: Glyph(name: 'no-such-glyph', size: 20)),
    );
    expect(tester.getSize(find.byType(Glyph)), Size.zero);
  });

  testWidgets('a marker glyph draws from the set it is handed', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: Glyph(
          name: 'amenity-water',
          set: GlyphSet.marker,
          size: 16,
          label: 'Water',
        ),
      ),
    );
    expect(tester.getSize(find.byType(Glyph)), const Size(16, 16));
    expect(find.bySemanticsLabel('Water'), findsOneWidget);
  });

  testWidgets('a glyph given no size is 16 across', (tester) async {
    await tester.pumpWidget(const Center(child: Glyph(name: 'check')));
    expect(tester.getSize(find.byType(Glyph)), const Size(16, 16));
  });
}
