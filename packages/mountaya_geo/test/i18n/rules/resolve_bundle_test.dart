import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  const english = <String, Object?>{
    'controls': {'zoomIn': 'Zoom in', 'zoomOut': 'Zoom out'},
    'title': 'Map',
  };
  const french = <String, Object?>{
    'controls': {'zoomIn': 'Zoom avant', 'zoomOut': 'Zoom arrière'},
    'title': 'Carte',
  };
  const bundle = WordBundle(
    english: english,
    translations: {Language.fr: french},
  );

  test('a language reads its translation and one with none reads English', () {
    expect(resolveBundle(bundle), same(english));
    expect(resolveBundle(bundle, language: Language('fr')), same(french));
    expect(resolveBundle(bundle, language: Language('de')), same(english));
  });

  test("a translation handed over stands ahead of the bundle's own", () {
    const plan = <String, Object?>{'title': 'Plan'};
    expect(
      resolveBundle(
        bundle,
        language: Language('fr'),
        handedOver: {Language('fr'): plan},
      ),
      same(plan),
    );
    expect(
      resolveBundle(
        bundle,
        language: Language('it'),
        handedOver: {Language('de'): plan},
      ),
      same(english),
    );
  });

  test(
    'a word written null is left out, and a list replaces as a word does',
    () {
      const listed = WordBundle(
        english: {
          'controls': {'zoomIn': 'Zoom in'},
          'title': 'Map',
          'steps': ['x', 'y'],
        },
      );
      expect(
        resolveBundle(
          listed,
          overrides: const WordOverrides.bySection({
            'controls': {'zoomIn': null},
            'title': 'Plan',
            'steps': ['a'],
          }),
        ),
        {
          'controls': {'zoomIn': 'Zoom in'},
          'title': 'Plan',
          'steps': ['a'],
        },
      );
    },
  );

  test('a key naming a prototype member is folded on in no SDK', () {
    expect(
      resolveBundle(
        bundle,
        overrides: const WordOverrides.bySection({
          'constructor': 'x',
          '__proto__': {'title': 'y'},
        }),
      ),
      same(english),
    );
  });

  // `CONTRACT-GAPS.md` asks whether a language key is matched exactly: it is,
  // so a spelling the bundle does not key reads English.
  test('a language is matched by its exact spelling', () {
    expect(resolveBundle(bundle, language: Language('FR')), same(english));
    expect(resolveBundle(bundle, language: Language('fr-CA')), same(english));
    expect(resolveBundle(bundle, language: Language('fr_CA')), same(english));
  });

  test('a key named prototype is folded on in no SDK either', () {
    expect(
      resolveBundle(
        bundle,
        overrides: const WordOverrides.bySection({
          'prototype': {'title': 'z'},
        }),
      ),
      same(english),
    );
  });

  test('an override that restates the words changes nothing', () {
    expect(
      resolveBundle(
        bundle,
        language: Language('fr'),
        overrides: const WordOverrides.bySection({
          'title': 'Carte',
          'controls': <String, Object?>{},
        }),
      ),
      same(french),
    );
  });

  test('an override naming a language and a section together is refused', () {
    expect(
      wordOverridesOf({
        'fr': {'title': 'Plan'},
        'title': 'Chart',
      }),
      isNull,
    );
    expect(
      wordOverridesOf({'de': null, 'fr': <String, Object?>{}}),
      WordOverrides.byLanguage({Language('fr'): <String, Object?>{}}),
    );
  });

  // `CONTRACT-GAPS.md`: two spellings of one text under canonical equivalence
  // are two texts, so a word restating the one beneath it in the other
  // spelling is a change.
  test('a word canonically equivalent to the one beneath it replaces it', () {
    final resolved = resolveBundle(
      bundle,
      language: Language('fr'),
      overrides: const WordOverrides.bySection({
        'controls': {'zoomOut': 'Zoom arrie\u0300re'},
      }),
    );
    expect(resolved, isNot(same(french)));
    expect(resolved['controls'], {
      'zoomIn': 'Zoom avant',
      'zoomOut': 'Zoom arrie\u0300re',
    });
  });

  // `CONTRACT-GAPS.md`: a resolved section keeps the order its words were
  // written in, the base's first and a word a layer adds after them, and is
  // compared by key in any order.
  test('a folded section keeps the order of the words beneath it, a word '
      'added last', () {
    final resolved = resolveBundle(
      bundle,
      overrides: const WordOverrides.bySection({
        'legend': 'Legend',
        'controls': {'reset': 'Reset', 'zoomIn': 'Enlarge'},
      }),
    );
    expect(resolved.keys, ['controls', 'title', 'legend']);
    expect((resolved['controls'] as Map<String, Object?>).keys, [
      'zoomIn',
      'zoomOut',
      'reset',
    ]);
  });
}
