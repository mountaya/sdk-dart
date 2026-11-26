import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.layers.poi-style` holds an entry for every declared category; these
/// hold the edges `CONTRACT-GAPS.md` answers: a category the vocabulary gains
/// later, and the letter case a category is matched in.
void main() {
  test('a category the table does not name has no style, its pin the '
      "caller's to draw", () {
    expect(poiStyleOf(const data_schema.POICategory('FERRY_TERMINAL')), isNull);
  });

  test('a category is matched by its scalars, letter case included', () {
    expect(poiStyleOf(data_schema.POICategory.hut), isNotNull);
    expect(poiStyleOf(const data_schema.POICategory('hut')), isNull);
    expect(poiStyleOf(const data_schema.POICategory('Hut')), isNull);
    // `PAR` then a Kelvin sign: a capital K under Unicode's case folding, and
    // no `K` here.
    expect(poiStyleOf(const data_schema.POICategory('PAR\u{212A}ING')), isNull);
  });
}
