import 'package:mountaya_geo/src/search/rules/canonical_decomposition.dart';
import 'package:test/test.dart';

void main() {
  test('a composed letter is written as its base and its marks', () {
    expect(canonicalDecomposition('Évian'), 'Évian');
    // A letter that decomposes into one that decomposes again is followed to
    // its end: ẵ is ă and a tilde, and ă is a and a breve.
    expect(canonicalDecomposition('ẵ'), 'ẵ');
    expect(canonicalDecomposition('plain'), 'plain');
  });

  test('a Hangul syllable is written as its jamo, by arithmetic', () {
    expect(canonicalDecomposition('가'), '가');
    expect(canonicalDecomposition('각'), '각');
    expect(canonicalDecomposition('힣'), '힣');
  });

  test('a run of marks is put in canonical order, stably', () {
    // A dot below (220) stands before a dot above (230), whatever order they
    // were written in; two marks of one class keep their order.
    expect(canonicalDecomposition('q̣̇'), 'q̣̇');
    expect(canonicalDecomposition('q́̀'), 'q́̀');
  });

  test('a singleton and a character beyond the basic plane decompose', () {
    expect(canonicalDecomposition('Å'), 'Å');
    expect(canonicalDecomposition('豈'), '豈');
    expect(canonicalDecomposition('\u{1d15e}'), '\u{1d157}\u{1d165}');
  });

  test('a stroke is no mark: nothing decomposes it', () {
    expect(canonicalDecomposition('ł'), 'ł');
    expect(canonicalDecomposition('ß'), 'ß');
  });

  test('a lone surrogate and an empty text are kept as they are', () {
    expect(canonicalDecomposition('\ud800'), '\ud800');
    expect(canonicalDecomposition(''), '');
  });
}
