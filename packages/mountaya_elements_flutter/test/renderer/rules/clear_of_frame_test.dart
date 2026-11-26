import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/clear_of_frame.dart';

/// The watermark's frame at the top-left corner of a safe area starting at
/// (0, 0): -4 from it on both axes, 180 wide and about 72 tall.
const Rect _frame = Rect.fromLTWH(-4, -4, 180, 75.65);
const Rect _bounds = Rect.fromLTWH(0, 0, 400, 600);

void main() {
  test('a box laying over no part of the frame stays where it is', () {
    const origin = Offset(200, 10);
    expect(
      clearOfFrame(
        origin,
        size: const Size(100, 50),
        frame: _frame,
        bounds: _bounds,
      ),
      origin,
    );
  });

  test('a box over the frame moves by the smallest move that clears it', () {
    // Near the frame's bottom, it moves down.
    expect(
      clearOfFrame(
        const Offset(20, 60),
        size: const Size(100, 50),
        frame: _frame,
        bounds: _bounds,
      ),
      Offset(20, _frame.bottom),
    );
    // Near the frame's right edge, it moves right.
    expect(
      clearOfFrame(
        const Offset(150, 10),
        size: const Size(100, 50),
        frame: _frame,
        bounds: _bounds,
      ),
      Offset(_frame.right, 10),
    );
  });

  test('a move that would leave the bounds is not taken', () {
    // Too wide to stand right of the frame: it stands below it.
    expect(
      clearOfFrame(
        const Offset(150, 10),
        size: const Size(300, 50),
        frame: _frame,
        bounds: _bounds,
      ),
      Offset(150, _frame.bottom),
    );
    // Too tall to stand below the frame on a short map: it stands right of it.
    expect(
      clearOfFrame(
        const Offset(20, 60),
        size: const Size(100, 80),
        frame: _frame,
        bounds: const Rect.fromLTWH(0, 0, 400, 120),
      ),
      Offset(_frame.right, 60),
    );
  });

  test('where nothing inside the bounds clears it, the box opens with its '
      "top at the frame's bottom", () {
    expect(
      clearOfFrame(
        const Offset(0, 0),
        size: const Size(250, 80),
        frame: _frame,
        bounds: const Rect.fromLTWH(0, 0, 300, 120),
      ),
      Offset(0, _frame.bottom),
    );
  });
}
