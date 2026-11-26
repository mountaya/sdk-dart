import 'package:mountaya_tool/src/conformance/contracts/registry.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// `published` of an entry, as the registry's YAML reads it.
Object? _published(String yaml) =>
    (loadYaml('published:\n$yaml') as YamlMap)['published'];

void main() {
  group('the Dart column of published', () {
    test(
      'is the list of names the mapping writes under dart, in its order',
      () {
        final column = readPublishedColumn(
          'transport.errors.structural',
          _published('''
  typescript:
    - isMountayaError
  dart:
    - isMountayaException
    - ApiException.status
  swift:
    - isMountayaError(_:)
  kotlin:
    - isMountayaException
'''),
        );
        expect(column.names, ['isMountayaException', 'ApiException.status']);
        expect(column.scoped, isFalse);
      },
    );

    test('is scoped where the mapping writes scoped, and an empty list stays '
        'a list', () {
      final scoped = readPublishedColumn(
        'studio.capabilities',
        _published('''
  typescript: [StudioCapabilities]
  dart: scoped
  swift: scoped
  kotlin: scoped
'''),
      );
      expect(scoped.names, isNull);
      expect(scoped.scoped, isTrue);
      final empty = readPublishedColumn(
        'geo.a',
        _published('''
  typescript: [a]
  dart: []
  swift: [a]
  kotlin: [a]
'''),
      );
      expect(empty.names, isEmpty);
      expect(empty.scoped, isFalse);
    });

    test('is none where the entry states no published', () {
      final column = readPublishedColumn('transport.dates.reviver', null);
      expect(column.names, isNull);
      expect(column.scoped, isFalse);
    });

    test('refuses the flat list from before the columns, a mapping of other '
        'columns, and a Dart column that is neither scoped nor names', () {
      for (final yaml in [
        '  - BaseUrls\n',
        '  typescript: [a]\n  swift: [a]\n  kotlin: [a]\n',
        '  typescript: [a]\n  dart: [a]\n  swift: [a]\n  kotlin: [a]\n  java: [a]\n',
        '  typescript: [a]\n  dart: unscoped\n  swift: [a]\n  kotlin: [a]\n',
        '  typescript: [a]\n  dart: [1]\n  swift: [a]\n  kotlin: [a]\n',
        '  typescript: [a]\n  dart:\n  swift: [a]\n  kotlin: [a]\n',
      ]) {
        expect(
          () => readPublishedColumn('geo.a', _published(yaml)),
          throwsA(isA<FormatException>()),
          reason: yaml,
        );
      }
      expect(
        () => readPublishedColumn('geo.a', 'BaseUrls'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
