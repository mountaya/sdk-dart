import 'package:mountaya_geo/src/format/engines/formatter_cache.dart';
import 'package:test/test.dart';

void main() {
  test('a held formatter is read again rather than built', () {
    final cache = FormatterCache(capacity: 2);
    var builds = 0;
    final first = cache.read<Object>('a', () {
      builds++;
      return Object();
    });
    final again = cache.read<Object>('a', () {
      builds++;
      return Object();
    });
    expect(identical(first, again), isTrue);
    expect(builds, 1);
  });

  test('the formatter read longest ago is dropped past the capacity', () {
    final cache = FormatterCache(capacity: 2);
    final a = cache.read<Object>('a', Object.new);
    cache
      ..read<Object>('b', Object.new)
      // Reading `a` again makes `b` the one read longest ago.
      ..read<Object>('a', Object.new)
      ..read<Object>('c', Object.new);
    expect(identical(cache.read<Object>('a', Object.new), a), isTrue);
    var rebuilt = false;
    cache.read<Object>('b', () {
      rebuilt = true;
      return Object();
    });
    expect(rebuilt, isTrue);
  });
}
