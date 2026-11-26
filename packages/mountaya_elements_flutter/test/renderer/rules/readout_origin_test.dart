import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/readout_origin.dart';

const Size _card = Size(288, 120);
const Rect _bounds = Rect.fromLTWH(0, 0, 800, 600);
const Rect _frame = Rect.fromLTWH(-4, -4, 180, 75.65);

void main() {
  test('the card stands with its top-left corner at the point', () {
    expect(
      readoutOrigin(
        point: const Offset(300, 200),
        card: _card,
        bounds: _bounds,
      ),
      const Offset(300, 200),
    );
  });

  test('it flips left of the point and above it where it would leave the '
      'safe area', () {
    expect(
      readoutOrigin(
        point: const Offset(700, 200),
        card: _card,
        bounds: _bounds,
      ),
      const Offset(412, 200),
    );
    expect(
      readoutOrigin(
        point: const Offset(300, 550),
        card: _card,
        bounds: _bounds,
      ),
      const Offset(300, 430),
    );
    // The safe area of a full-bleed map: the card keeps above the home
    // indicator.
    expect(
      readoutOrigin(
        point: const Offset(300, 500),
        card: _card,
        bounds: const Rect.fromLTRB(0, 47, 800, 566),
      ),
      const Offset(300, 380),
    );
  });

  test('it is moved back inside a safe area too small for either flip', () {
    expect(
      readoutOrigin(
        point: const Offset(150, 60),
        card: _card,
        bounds: const Rect.fromLTWH(0, 0, 300, 140),
      ),
      Offset.zero,
    );
  });

  test('then it moves clear of the frame by the smallest move', () {
    expect(
      readoutOrigin(
        point: const Offset(60, 40),
        card: _card,
        bounds: _bounds,
        keepClear: _frame,
      ),
      Offset(60, _frame.bottom),
    );
    // No frame held, the card stays at the point.
    expect(
      readoutOrigin(point: const Offset(60, 40), card: _card, bounds: _bounds),
      const Offset(60, 40),
    );
  });

  test('where nothing inside the map clears the frame, the card opens with '
      "its top at the frame's bottom", () {
    final origin = readoutOrigin(
      point: const Offset(20, 20),
      card: _card,
      bounds: const Rect.fromLTWH(0, 0, 300, 140),
      keepClear: _frame,
    );
    expect(origin.dy, _frame.bottom);
  });
}
