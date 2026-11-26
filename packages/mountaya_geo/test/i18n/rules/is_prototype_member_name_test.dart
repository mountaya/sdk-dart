import 'package:mountaya_geo/src/i18n/rules/is_prototype_member_name.dart';
import 'package:test/test.dart';

void main() {
  test('the three members every JavaScript object has, and no other', () {
    for (final key in ['__proto__', 'constructor', 'prototype']) {
      expect(isPrototypeMemberName(key), isTrue, reason: key);
    }
    for (final key in ['proto', '__proto', 'Constructor', 'prototypes', '']) {
      expect(isPrototypeMemberName(key), isFalse, reason: key);
    }
  });
}
