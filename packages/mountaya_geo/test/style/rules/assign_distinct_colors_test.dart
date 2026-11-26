import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.style.segment-colors` asks batches the colours left still cover, and reserves colours
/// written in the palette's case; these hold the edges `CONTRACT-GAPS.md` answers past them, as
/// both native SDKs answer them.
void main() {
  test('a batch asking more than the colours left takes each in turn', () {
    // Ten reserved leave two, so the stride is one and the third wraps past the last.
    expect(assignDistinctColors(3, livelyPalette.sublist(0, 10)), [
      '#fab005',
      '#fd7e14',
      '#fab005',
    ]);
  });

  test('a batch with every colour reserved takes from the whole palette', () {
    expect(assignDistinctColors(3, livelyPalette), [
      '#fa5252',
      '#4c6ef5',
      '#40c057',
    ]);
  });

  test('a count under one is no colour', () {
    expect(assignDistinctColors(0, const []), isEmpty);
    expect(assignDistinctColors(-2, const ['#fa5252']), isEmpty);
  });

  test(
    "a reserved colour is compared with the ASCII capitals folded, and answered in the palette's spelling",
    () {
      expect(assignDistinctColors(3, const ['#FA5252', '#E64980']), [
        '#be4bdb',
        '#228be6',
        '#40c057',
      ]);
      expect(
        assignDistinctColors(
          2,
          const ['#fa5252'],
          palette: const ['#FA5252', '#E64980', '#BE4BDB'],
        ),
        ['#E64980', '#BE4BDB'],
      );
    },
  );

  test(
    'a reserved colour has nothing but its ASCII capitals folded, and is not trimmed',
    () {
      // The Kelvin sign is `k` under Unicode's case mapping, and no ASCII capital.
      expect(
        assignDistinctColors(
          1,
          const ['#\u212aaaaaa'],
          palette: const ['#kaaaaa', '#000000'],
        ),
        ['#kaaaaa'],
      );
      expect(assignDistinctColors(1, const [' #fa5252']), ['#fa5252']);
    },
  );
}
