import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/safe_area_in.dart';

/// A phone's window in landscape: the status bar and a notch above, a cutout
/// on the left and the home indicator below.
const EdgeInsets _padding = EdgeInsets.fromLTRB(30, 47, 0, 34);
const Size _window = Size(800, 600);

void main() {
  test('a box drawn full bleed leaves out every inset', () {
    expect(
      safeAreaIn(_padding, window: _window, box: Offset.zero & _window),
      const Rect.fromLTRB(30, 47, 800, 566),
    );
  });

  test('an inset reaches only the part of the box it covers', () {
    // A box laid out below the status bar and right of the cutout starts its
    // safe area at its own corner, and keeps the home indicator out below.
    expect(
      safeAreaIn(
        _padding,
        window: _window,
        box: const Rect.fromLTWH(40, 100, 400, 480),
      ),
      const Rect.fromLTRB(0, 0, 400, 466),
    );
    // A box under part of the status bar keeps out what lies under it alone.
    expect(
      safeAreaIn(
        _padding,
        window: _window,
        box: const Rect.fromLTWH(10, 20, 200, 100),
      ),
      const Rect.fromLTRB(20, 27, 200, 100),
    );
  });

  test('the safe area never leaves the box, and is empty where the insets '
      'cover it whole', () {
    final covered = safeAreaIn(
      _padding,
      window: _window,
      box: const Rect.fromLTWH(0, 0, 20, 40),
    );
    expect(covered.isEmpty, isTrue);
    expect(covered.left, lessThanOrEqualTo(20));
    expect(covered.top, lessThanOrEqualTo(40));
    expect(covered.right, lessThanOrEqualTo(20));
    expect(covered.bottom, lessThanOrEqualTo(40));
  });
}
