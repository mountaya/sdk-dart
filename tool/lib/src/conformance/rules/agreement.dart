import 'package:test/test.dart';

import '../contracts/tolerance.dart';

/// Where [actual] departs from [expected], or `null` where they agree.
///
/// Maps agree where they hold the same keys and every value agrees; lists where they hold as
/// many items and each agrees in order; numbers within [tolerance], or exactly where none is
/// given, an integer and a double of one value agreeing and a number that is not finite agreeing
/// with itself alone; anything else by `==`. The answer names the path of the first departure.
String? disagreement(
  Object? actual,
  Object? expected, {
  Tolerance? tolerance,
}) => _disagreement(actual, expected, tolerance, r'$');

/// Whether [actual] agrees with [expected], as [disagreement] reads them.
bool agrees(Object? actual, Object? expected, {Tolerance? tolerance}) =>
    disagreement(actual, expected, tolerance: tolerance) == null;

/// Fails the running test where [actual] does not agree with [expected].
void expectAgrees(
  Object? actual,
  Object? expected, {
  Tolerance? tolerance,
  String? reason,
}) {
  final departure = disagreement(actual, expected, tolerance: tolerance);
  if (departure != null) {
    fail(
      '${reason == null ? '' : '$reason: '}$departure\n'
      '  actual:   $actual\n'
      '  expected: $expected',
    );
  }
}

String? _disagreement(
  Object? actual,
  Object? expected,
  Tolerance? tolerance,
  String path,
) {
  if (expected is num && actual is num) {
    final admits =
        tolerance?.admits(actual, expected) ?? _exactly(actual, expected);
    return admits
        ? null
        : '$path: $actual is not $expected${tolerance == null ? '' : ' ($tolerance)'}';
  }
  if (expected is Map) {
    if (actual is! Map) return '$path: expected a map, found ${_kind(actual)}';
    final missing = expected.keys
        .where((key) => !actual.containsKey(key))
        .toList();
    if (missing.isNotEmpty) return '$path: missing ${missing.join(', ')}';
    final extra = actual.keys
        .where((key) => !expected.containsKey(key))
        .toList();
    if (extra.isNotEmpty) return '$path: unexpected ${extra.join(', ')}';
    for (final key in expected.keys) {
      final departure = _disagreement(
        actual[key],
        expected[key],
        tolerance,
        '$path.$key',
      );
      if (departure != null) return departure;
    }
    return null;
  }
  if (expected is List) {
    if (actual is! List) {
      return '$path: expected a list, found ${_kind(actual)}';
    }
    if (actual.length != expected.length) {
      return '$path: ${actual.length} items, expected ${expected.length}';
    }
    for (var i = 0; i < expected.length; i++) {
      final departure = _disagreement(
        actual[i],
        expected[i],
        tolerance,
        '$path[$i]',
      );
      if (departure != null) return departure;
    }
    return null;
  }
  return actual == expected
      ? null
      : '$path: ${_show(actual)} is not ${_show(expected)}';
}

bool _exactly(num actual, num expected) {
  final a = actual.toDouble();
  final e = expected.toDouble();
  if (a.isNaN || e.isNaN) return a.isNaN && e.isNaN;
  return a == e;
}

String _kind(Object? value) =>
    value == null ? 'null' : value.runtimeType.toString();

String _show(Object? value) => value is String ? '"$value"' : '$value';
