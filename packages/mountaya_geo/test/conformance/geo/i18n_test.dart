import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  conformance('geo.i18n.bundle-resolution', (c) {
    final input = c.inputMap;
    final bundle = _map(input['bundle'], 'bundle');
    final base = _languages(bundle['base']);
    final english = base['en'] ?? fail("the bundle's base carries no English");
    WordOverrides? overrides;
    if (input['overrides'] case final Object written) {
      overrides = wordOverridesOf(_map(written, 'overrides'));
      if (overrides == null) {
        expectAgrees('refused', c.expect);
        return;
      }
    }
    final resolved = resolveBundle(
      WordBundle(
        english: english,
        translations: {
          for (final MapEntry(:key, :value) in base.entries)
            if (key != 'en') Language(key): value,
        },
        partial: {
          for (final MapEntry(:key, :value) in _languages(
            bundle['partial'],
          ).entries)
            Language(key): value,
        },
      ),
      language: Language(input['language'] as String? ?? 'en'),
      overrides: overrides,
      handedOver: {
        for (final MapEntry(:key, :value) in _languages(
          input['translations'],
        ).entries)
          Language(key): value,
      },
    );
    expectAgrees(resolved, c.expect);
  });

  conformance('geo.i18n.localized-name', (c) {
    final entry = _map(c.inputMap['entry'], 'entry');
    final locales = _map(entry['locales'], 'locales');
    final names = <Language, String?>{
      for (final MapEntry(:key, :value) in locales.entries)
        Language(key): switch (value) {
          final Map<String, Object?> strings => strings['name'] as String?,
          _ => null,
        },
    };
    expectAgrees(
      localizedName(
        names,
        entry['slug'] as String,
        c.inputMap['language'] as String?,
      ),
      c.expect,
    );
  });

  conformance('geo.i18n.nested-scope', (c) {
    var scope = ElementsScope.standard;
    for (final written in c.inputMap['scopes'] as List<Object?>) {
      scope = scopeOf(scope, _statement(_map(written, 'a scope')));
    }
    expectAgrees({
      'glyphs': {
        'controls': _nameOf(scope.controlGlyphs),
        'markers': _nameOf(scope.markerGlyphs),
      },
      'language': scope.language,
      'locale': scope.locale,
      'words': {
        'controls': {
          'zoomIn': scope.word('controls.zoomIn'),
          'zoomOut': scope.word('controls.zoomOut'),
        },
      },
    }, c.expect);
  });

  conformance('geo.i18n.counted-words', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final language = Language(input['language'] as String);
    final path = input['word'] as String;
    // A case's `template` is the reader's own text for the word, handed over
    // as a host's words in that language, which the bundle resolves in place
    // of the table's.
    WordOverrides? overrides;
    if (input['template'] case final Object template) {
      if (template is! String) fail('`template` is no text: $template');
      Object? words = template;
      for (final key in path.split('.').reversed) {
        words = {key: words};
      }
      overrides =
          wordOverridesOf(<String, Object?>{language: words}) ??
          fail('`$language` is no language a host\'s words name');
    }
    // A case's `forms` are a counted word's forms a host's words state, in a
    // language the table may not hold, handed over as that language's words.
    var handedOver = const <Language, Map<String, Object?>>{};
    if (input['forms'] case final Object forms) {
      if (forms is! Map<String, Object?>) fail('`forms` is no object: $forms');
      Object? words = forms;
      for (final key in path.split('.').reversed) {
        words = {key: words};
      }
      handedOver = {language: words as Map<String, Object?>};
    }
    final words = resolveBundle(
      WordBundle.elements,
      language: language,
      overrides: overrides,
      handedOver: handedOver,
    );
    Object? word = words;
    for (final key in path.split('.')) {
      word = _map(word, path)[key];
    }
    if (input['count'] case final num count) {
      final text = countedText(word, count.toInt(), language);
      expect(text, isNotNull, reason: '`$path` is no counted word');
      expectAgrees(text, c.expect);
      return;
    }
    if (word is! String) fail('`$path` is no template');
    // A case states `values`, each by its placeholder's name, where the
    // element hands the template several, and `value` where it hands one.
    if (input['values'] case final Object values) {
      if (values is! Map<String, Object?>) fail('`values` is no object');
      expectAgrees(
        filledTextByName(word, {
          for (final MapEntry(:key, :value) in values.entries)
            key: value is String ? value : fail('`$key` is no text'),
        }),
        c.expect,
      );
      return;
    }
    expectAgrees(filledText(word, input['value'] as String), c.expect);
  });
}

Map<String, Object?> _map(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object'),
};

/// The words per language [json] writes, keyed by the wire's spelling of each
/// language, or none where it writes nothing.
Map<String, Map<String, Object?>> _languages(Object? json) {
  if (json == null) return const {};
  return {
    for (final MapEntry(:key, :value) in _map(json, 'languages').entries)
      key: _map(value, key),
  };
}

/// The statement a fixture's scope writes, its words read as JSON writes them
/// and its glyph sets by name.
ElementsScopeStatement _statement(Map<String, Object?> written) {
  WordOverrides? words;
  if (written['words'] case final Object json) {
    words =
        wordOverridesOf(_map(json, 'words')) ??
        fail('the words name a language and a section together');
  }
  return ElementsScopeStatement(
    language: switch (written['language']) {
      final String language => Language(language),
      _ => null,
    },
    locale: written['locale'] as String?,
    words: words,
    controlGlyphs: _glyphSet(written['controlGlyphs'] as String?),
    markerGlyphs: _glyphSet(written['markerGlyphs'] as String?),
  );
}

/// The set a fixture names: the bundled control set, `bundled-controls`, the
/// bundled marker set, `bundled-markers`, or a licensed set of the host's own
/// under any other name, which holds a glyph no rule here draws.
GlyphSet? _glyphSet(String? name) => switch (name) {
  null => null,
  'bundled-controls' => GlyphSet.control,
  'bundled-markers' => GlyphSet.marker,
  final String other =>
    GlyphSet.of(
          other,
          GlyphSetPaint.stroke,
          markup: const {'zoom-in': '<path d="M0 0"/>'},
        ) ??
        fail('no set can be named `$other`'),
};

/// The name a fixture gives [set].
String _nameOf(GlyphSet set) {
  if (set == GlyphSet.control) return 'bundled-controls';
  if (set == GlyphSet.marker) return 'bundled-markers';
  return set.name;
}
