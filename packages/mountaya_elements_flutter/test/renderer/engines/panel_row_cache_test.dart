import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/panel_row_cache.dart';

void main() {
  test(
    'hands back the row built for equal values, and builds one for others',
    () {
      final rows = PanelRowCache();
      var built = 0;
      Widget build() {
        built += 1;
        return const SizedBox();
      }

      final first = rows.row('food', (label: 'Food', isChecked: true), build);
      final again = rows.row('food', (label: 'Food', isChecked: true), build);
      expect(identical(first, again), isTrue);
      expect(built, 1);

      rows.row('food', (label: 'Food', isChecked: false), build);
      rows.row('water', (label: 'Water', isChecked: true), build);
      expect(built, 3);
      expect(rows.length, 2);
    },
  );

  test('lets go of the rows a panel no longer draws', () {
    final rows = PanelRowCache();
    var built = 0;
    Widget build() {
      built += 1;
      return const SizedBox();
    }

    rows
      ..row('food', 1, build)
      ..row('water', 1, build)
      ..retain({'water'});
    expect(rows.length, 1);
    rows.row('food', 1, build);
    expect(built, 3, reason: 'a row let go of is built again');
  });
}
