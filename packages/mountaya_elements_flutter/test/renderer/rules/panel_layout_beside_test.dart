import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/panel_layout_beside.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const Rect _wide = Rect.fromLTWH(0, 20, 800, 600);
const Rect _narrow = Rect.fromLTWH(0, 20, 390, 700);

void main() {
  test('a toggle in the upper half opens its panel down from its top', () {
    expect(
      panelLayoutBeside(
        toggle: const Rect.fromLTWH(750, 120, 44, 44),
        area: _wide,
      ),
      panelLayoutOf(mapWidth: 800, mapHeight: 600, topInset: 100),
    );
  });

  test('a toggle above the area opens its panel at the area\'s top', () {
    expect(
      panelLayoutBeside(
        toggle: const Rect.fromLTWH(750, 0, 44, 44),
        area: _wide,
      ),
      panelLayoutOf(mapWidth: 800, mapHeight: 600, topInset: 0),
    );
  });

  test('a toggle in the lower half opens a panel as tall as the area', () {
    expect(
      panelLayoutBeside(
        toggle: const Rect.fromLTWH(750, 500, 44, 44),
        area: _wide,
      ),
      panelLayoutOf(mapWidth: 800, mapHeight: 600, topInset: 0),
    );
  });

  test('the centre on the half line still opens the panel down', () {
    final layout = panelLayoutBeside(
      toggle: const Rect.fromLTWH(750, 298, 44, 44),
      area: _wide,
    );
    expect(layout.maxHeight, 600 - 278);
  });

  test('a panel filling a narrow map keeps the inset from both sides', () {
    final layout = panelLayoutBeside(
      toggle: const Rect.fromLTWH(336, 70, 44, 44),
      area: _narrow,
    );
    final standard = panelLayoutOf(mapWidth: 390, mapHeight: 700, topInset: 50);
    expect(layout.fills, isTrue);
    expect(layout.width, 390 - 2 * panelFillInset);
    expect(layout.maxHeight, standard.maxHeight);
    expect(layout.pictureHeight, standard.pictureHeight);
  });

  test('the fill width is never below 0', () {
    final layout = panelLayoutBeside(
      toggle: const Rect.fromLTWH(0, 0, 10, 10),
      area: const Rect.fromLTWH(0, 0, 12, 100),
    );
    expect(layout.width, 0);
  });
}
