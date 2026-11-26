import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.style.segment-colors` reads finite positions within an integer's range; these hold the
/// positions past them as `CONTRACT-GAPS.md` answers them, as both native SDKs answer them.
void main() {
  test('an infinite position reads the first colour, as NaN does', () {
    expect(segmentColorAt(double.infinity), livelyPalette.first);
    expect(segmentColorAt(double.negativeInfinity), livelyPalette.first);
    expect(segmentColorAt(double.nan), livelyPalette.first);
  });

  test("a position past an integer's range wraps exactly as the number it is", () {
    // 1e20 is ten to the twentieth exactly, 4 past a multiple of twelve, and -1e20 is 8 past one.
    expect(segmentColorAt(1e20), livelyPalette[4]);
    expect(segmentColorAt(-1e20), livelyPalette[8]);
    // The double written 1e300 is a multiple of twelve, whatever ten to the 300th would read.
    expect(segmentColorAt(1e300), livelyPalette.first);
  });
}
