import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/text_layout_cache.dart';

void main() {
  const style = TextStyle(fontSize: 10);

  test('a text is laid out once per style, text scale and direction', () {
    final cache = TextLayoutCache();
    addTearDown(cache.dispose);
    final first = cache.layout('Refuge', style);
    expect(identical(cache.layout('Refuge', style), first), isTrue);
    expect(cache.length, 1);

    final larger = cache.layout(
      'Refuge',
      style,
      textScaler: const TextScaler.linear(2),
    );
    expect(identical(larger, first), isFalse);
    expect(larger.width, greaterThan(first.width));
    final mirrored = cache.layout(
      'Refuge',
      style,
      textDirection: TextDirection.rtl,
    );
    expect(identical(mirrored, first), isFalse);
    expect(cache.length, 3);
  });

  test('it lets every text go as it grows past its bound', () {
    final cache = TextLayoutCache();
    addTearDown(cache.dispose);
    for (var index = 0; index < 128; index += 1) {
      cache.layout('Place $index', style);
    }
    expect(cache.length, 128);
    cache.layout('One more', style);
    expect(cache.length, 1);
  });

  test('dispose lets every text go', () {
    final cache = TextLayoutCache()..layout('Refuge', style);
    cache.dispose();
    expect(cache.length, 0);
  });
}
