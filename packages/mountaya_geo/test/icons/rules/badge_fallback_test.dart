import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test(
    "a stack's letter is the first character a reader sees, in capitals",
    () {
      expect(badgeFallback('👨‍👩‍👧 Family', BadgeSurface.stack), '👨‍👩‍👧');
      expect(badgeFallback('🇫🇷 Water', BadgeSurface.stack), '🇫🇷');
      expect(badgeFallback('ǆ', BadgeSurface.stack), 'Ǆ');
      expect(badgeFallback('', BadgeSurface.stack), '');
    },
  );

  // `CONTRACT-GAPS.md` asks which Unicode version segments the cluster: `package:characters`
  // carries its own tables, Unicode 16.0.0's, so the conjunct rule Unicode 15.1 added reads
  // KA, VIRAMA and SSA as one character on every host.
  test('an Indic conjunct is one character, as Unicode 15.1 reads it', () {
    expect(
      badgeFallback(
        '\u0915\u094d\u0937\u0947\u0924\u094d\u0930',
        BadgeSurface.stack,
      ),
      '\u0915\u094d\u0937\u0947',
    );
  });
}
