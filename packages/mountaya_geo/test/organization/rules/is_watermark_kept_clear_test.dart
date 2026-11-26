import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('the frame is held while the read waits, and in every state that '
      'draws the mark', () {
    for (final read in OrganizationRead.values) {
      if (read == OrganizationRead.answered) continue;
      expect(isWatermarkKeptClear(read, whiteLabel: false), isTrue);
      expect(isWatermarkKeptClear(read, whiteLabel: true), isTrue);
    }
  });

  test('the frame is released only once the read answers white label', () {
    expect(
      isWatermarkKeptClear(OrganizationRead.answered, whiteLabel: false),
      isTrue,
    );
    expect(
      isWatermarkKeptClear(OrganizationRead.answered, whiteLabel: true),
      isFalse,
    );
  });
}
