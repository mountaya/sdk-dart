import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/marker_label_origin.dart';

const Size _label = Size(80, 24);
const Rect _bounds = Rect.fromLTWH(0, 0, 800, 600);
const Rect _frame = Rect.fromLTWH(-4, -4, 180, 75.65);

void main() {
  test('the label stands past its point toward the end its text runs to, '
      'centred on its height', () {
    expect(
      markerLabelOrigin(
        point: const Offset(300, 200),
        label: _label,
        offset: 18,
        isRightToLeft: false,
        bounds: _bounds,
      ),
      const Offset(318, 188),
    );
    expect(
      markerLabelOrigin(
        point: const Offset(300, 200),
        label: _label,
        offset: 18,
        isRightToLeft: true,
        bounds: _bounds,
      ),
      const Offset(202, 188),
    );
  });

  test('it keeps to the safe area, moved back inside at an edge', () {
    // Past the right edge and under the status bar of a full-bleed map.
    expect(
      markerLabelOrigin(
        point: const Offset(760, 50),
        label: _label,
        offset: 18,
        isRightToLeft: false,
        bounds: const Rect.fromLTRB(0, 47, 800, 566),
      ),
      const Offset(720, 47),
    );
  });

  test('then it moves clear of the frame by the smallest move, as the '
      'readout does', () {
    // Below the frame, the shorter move.
    expect(
      markerLabelOrigin(
        point: const Offset(60, 40),
        label: _label,
        offset: 18,
        isRightToLeft: false,
        bounds: _bounds,
        keepClear: _frame,
      ),
      Offset(78, _frame.bottom),
    );
    // To its right, the shorter move for a label high on the frame and
    // reaching past its right edge.
    expect(
      markerLabelOrigin(
        point: const Offset(100, 20),
        label: _label,
        offset: 18,
        isRightToLeft: false,
        bounds: _bounds,
        keepClear: _frame,
      ),
      Offset(_frame.right, 8),
    );
    // No frame held, the label stays beside its point.
    expect(
      markerLabelOrigin(
        point: const Offset(60, 40),
        label: _label,
        offset: 18,
        isRightToLeft: false,
        bounds: _bounds,
      ),
      const Offset(78, 28),
    );
  });

  test('where nothing inside the safe area clears the frame, the label '
      "stands with its top at the frame's bottom", () {
    final origin = markerLabelOrigin(
      point: const Offset(40, 30),
      label: const Size(280, 24),
      offset: 18,
      isRightToLeft: false,
      bounds: const Rect.fromLTWH(0, 0, 300, 80),
      keepClear: _frame,
    );
    expect(origin.dy, _frame.bottom);
  });
}
