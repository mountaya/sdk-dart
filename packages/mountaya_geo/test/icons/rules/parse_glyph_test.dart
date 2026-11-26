import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  // `CONTRACT-GAPS.md` asks whether the order an object's members are written
  // in is part of the answer: a shape keeps its attributes in the order the
  // markup first writes them, a Dart map being a linked one, and is compared
  // by key in any order.
  test('a shape keeps its attributes in the order the markup writes them, '
      'and compares them in any order', () {
    final shapes = parseGlyph(
      '<path stroke="currentColor" d="M0 0L1 1" fill="none"/>',
    );
    expect(shapes.single.attributes.keys, ['stroke', 'd', 'fill']);
    expect(
      shapes.single,
      const GlyphShape(
        tag: 'path',
        attributes: {'d': 'M0 0L1 1', 'fill': 'none', 'stroke': 'currentColor'},
      ),
    );
  });
}
