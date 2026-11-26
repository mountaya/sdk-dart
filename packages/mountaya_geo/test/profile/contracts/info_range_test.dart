import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `CONTRACT-GAPS.md`, `geo.camera.route-content`: every Geo value compares as a route does, `NaN`
/// the same as `NaN` and 0 another than -0, which Dart's own `==` on a `double` holds neither of.
void main() {
  test('two ranges whose value is no number are one, and hash alike', () {
    const range = InfoRange<double>(
      fromIndex: 0,
      toIndex: 1,
      value: double.nan,
    );
    const again = InfoRange<double>(
      fromIndex: 0,
      toIndex: 1,
      value: double.nan,
    );

    expect(range, again);
    expect(range.hashCode, again.hashCode);
  });

  test('a range at -0 is another than one at 0', () {
    expect(
      const InfoRange<double>(fromIndex: 0, toIndex: 1, value: -0.0),
      isNot(const InfoRange<double>(fromIndex: 0, toIndex: 1, value: 0.0)),
    );
  });

  test('two ranges are equal where their indexes and values are', () {
    expect(
      const InfoRange(fromIndex: 2, toIndex: 5, value: 'gravel'),
      const InfoRange(fromIndex: 2, toIndex: 5, value: 'gravel'),
    );
    expect(
      const InfoRange(fromIndex: 2, toIndex: 5, value: 'gravel'),
      isNot(const InfoRange(fromIndex: 2, toIndex: 6, value: 'gravel')),
    );
  });
}
