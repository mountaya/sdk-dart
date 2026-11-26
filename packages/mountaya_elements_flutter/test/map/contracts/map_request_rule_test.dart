import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

void main() {
  test('two rules written alike are one rule', () {
    MapRequestRule rule(String pattern, Map<String, String> headers) =>
        MapRequestRule(pattern: RegExp(pattern), headers: headers);
    final tiles = rule(r'^https://tiles\.example\.test/', {'X-Trace': 'on'});
    expect(tiles, rule(r'^https://tiles\.example\.test/', {'X-Trace': 'on'}));
    expect(
      tiles.hashCode,
      rule(r'^https://tiles\.example\.test/', {'X-Trace': 'on'}).hashCode,
    );
    expect(tiles, isNot(rule(r'^https://tiles\.example\.test/', {})));
    expect(
      tiles,
      isNot(rule(r'^https://tiles\.example\.test', {'X-Trace': 'on'})),
    );
    expect(
      tiles,
      isNot(
        MapRequestRule(
          pattern: RegExp(
            r'^https://tiles\.example\.test/',
            caseSensitive: false,
          ),
          headers: const {'X-Trace': 'on'},
        ),
      ),
    );
  });

  test('a rule holds its headers as it was given them, and names no value', () {
    final given = {'Authorization': 'Bearer secret'};
    final rule = MapRequestRule(pattern: RegExp('tiles'), headers: given);
    given['Authorization'] = 'Bearer other';
    expect(rule.headers, {'Authorization': 'Bearer secret'});
    expect(() => rule.headers['X'] = 'y', throwsUnsupportedError);
    expect(rule.toString(), isNot(contains('secret')));
    expect(rule.toString(), contains('Authorization'));
  });
}
