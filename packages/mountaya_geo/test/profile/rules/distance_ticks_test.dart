import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.distance-ticks` reads ranges a few kilometers from zero; this
/// holds the edge `CONTRACT-GAPS.md` answers past them, as `sdk-swift` does.
void main() {
  test('a range past 2^53 steps from zero ends its stops rather than loop', () {
    // 10^18 km over a span of 256 km: the step is 50 km, so the first stop is
    // the 2e16th multiple, past where a double counts a next one.
    final ticks = distanceTicks(1e21, 1e21 + 2e5, UnitLength.metric);
    expect(ticks, hasLength(1));
    expect(ticks.single.value, 1e18);
    expect(ticks.single.meters, 1e21);
    expect(ticks.single.fractionDigits, 0);
  });
}
