import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('folds ASCII capitals alone, and trims nothing', () {
    expect(poiCategoryOf('Parking')?.value, 'PARKING');
    expect(poiCategoryOf(' cafe'), isNull);
    expect(poiCategoryOf('ＣＡＦＥ'), isNull);
    // A Kelvin sign folds to a `k` under Unicode's case mapping, and to
    // nothing here.
    expect(poiCategoryOf('PARKING'), isNull);
  });
}
