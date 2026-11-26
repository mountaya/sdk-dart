import 'package:mountaya_geo/src/search/rules/canonical_composition.dart';
import 'package:test/test.dart';

void main() {
  test('a base and the marks that compose with it are one letter', () {
    expect(canonicalComposition('Évian'), 'Évian');
    expect(canonicalComposition('ẵ'), 'ẵ');
    expect(canonicalComposition('ガ'), 'ガ');
  });

  test('Hangul jamo compose into their syllable, by arithmetic', () {
    expect(canonicalComposition('가'), '가');
    expect(canonicalComposition('각'), '각');
    expect(canonicalComposition('각'), '각');
  });

  test('a mark that composes with nothing is kept beside its base', () {
    expect(canonicalComposition('q́'), 'q́');
  });

  test('a mark blocked by another of its class is kept apart', () {
    // The grave is blocked from the a by the acute, of the same class.
    expect(canonicalComposition('á̀'), 'á̀');
    // A dot below composes first, whatever order it was written in.
    expect(canonicalComposition('ṩ'), 'ṩ');
  });

  test('a character excluded from composition is never made', () {
    expect(canonicalComposition('क़'), 'क़');
    expect(canonicalComposition('Å'), 'Å');
    expect(canonicalComposition('豈'), '豈');
  });

  test('a text opening with a mark composes nothing into it', () {
    expect(canonicalComposition('́e'), '́e');
    expect(canonicalComposition(''), '');
  });
}
