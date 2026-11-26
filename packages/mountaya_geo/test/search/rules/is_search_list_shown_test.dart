import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('the list shows while the focus stands over a query not dismissed', () {
    expect(
      isSearchListShown(hasFocus: true, query: 'Mont', isDismissed: false),
      isTrue,
    );
  });

  test('no list shows without the focus, or once the reader dismissed it', () {
    expect(
      isSearchListShown(hasFocus: false, query: 'Mont', isDismissed: false),
      isFalse,
    );
    expect(
      isSearchListShown(hasFocus: true, query: 'Mont', isDismissed: true),
      isFalse,
    );
  });

  test('a query of white space alone shows no list', () {
    for (final query in ['', '   ', '\t\n', '  ﻿']) {
      expect(
        isSearchListShown(hasFocus: true, query: query, isDismissed: false),
        isFalse,
        reason: '`$query`',
      );
    }
  });
}
