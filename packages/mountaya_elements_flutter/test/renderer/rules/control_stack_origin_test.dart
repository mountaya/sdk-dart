import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/contracts/map_corner.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/control_stack_origin.dart';

const Size _stack = Size(44, 200);

/// A full-bleed map's safe area: the status bar above, the home indicator
/// below.
const Rect _safeArea = Rect.fromLTRB(0, 47, 400, 566);

/// The frame at the safe area's corner.
const Rect _frame = Rect.fromLTWH(-4, 43, 180, 75.65);

void main() {
  test('a stack stands its inset inside the safe area at its corner', () {
    Offset at(MapCorner corner) => controlStackOrigin(
      corner: corner,
      stack: _stack,
      safeArea: _safeArea,
      inset: 10,
    );
    expect(at(MapCorner.topLeft), const Offset(10, 57));
    expect(at(MapCorner.topRight), const Offset(346, 57));
    expect(at(MapCorner.bottomLeft), const Offset(10, 356));
    expect(at(MapCorner.bottomRight), const Offset(346, 356));
  });

  test('a top-left stack starts below the frame, as far from it as from the '
      'safe area', () {
    expect(
      controlStackOrigin(
        corner: MapCorner.topLeft,
        stack: _stack,
        safeArea: _safeArea,
        inset: 10,
        keepClear: _frame,
      ),
      Offset(10, _frame.bottom + 10),
    );
  });

  test('a stack in any other corner moves only where it would lay over the '
      'frame', () {
    // A wide map: the top-right stack stays.
    expect(
      controlStackOrigin(
        corner: MapCorner.topRight,
        stack: _stack,
        safeArea: _safeArea,
        inset: 10,
        keepClear: _frame,
      ),
      const Offset(346, 57),
    );
    // A map too narrow for both: the top-right stack stands below the frame.
    expect(
      controlStackOrigin(
        corner: MapCorner.topRight,
        stack: _stack,
        safeArea: const Rect.fromLTRB(0, 47, 200, 566),
        inset: 10,
        keepClear: _frame,
      ),
      Offset(146, _frame.bottom + 10),
    );
    // A short map: the bottom-left stack stands right of the frame.
    expect(
      controlStackOrigin(
        corner: MapCorner.bottomLeft,
        stack: _stack,
        safeArea: const Rect.fromLTRB(0, 47, 400, 300),
        inset: 10,
        keepClear: _frame,
      ),
      Offset(_frame.right + 10, 90),
    );
  });
}
