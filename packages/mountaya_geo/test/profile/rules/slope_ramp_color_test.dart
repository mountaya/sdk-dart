import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.slope-ramp` names no channel exactly halfway between two whole numbers; these hold
/// the tie as `CONTRACT-GAPS.md` answers it, as both native SDKs answer it: to the nearest, a half
/// away from zero, which a channel's value, never under zero, reads as a half up.
void main() {
  test('a channel halfway between two whole numbers rounds away from zero', () {
    // Halfway from #66bb6a to #ffeb3b: red 178.5 and blue 82.5 round up, green is 211 exactly.
    expect(slopeRampColor(2.5), '#b3d353');
    // Halfway from #64b5f6 to #29b6f6: red 70.5 and green 181.5 round up.
    expect(slopeRampColor(-2.5), '#47b6f6');
  });
}
