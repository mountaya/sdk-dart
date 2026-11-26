import 'dart:convert';

import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:mountaya_tool/src/report/rules/conformance_report.dart';
import 'package:test/test.dart';

String _events(List<(String, String, {bool skipped})> tests) => [
  '{"protocolVersion":"0.1.1","runnerVersion":"1.32.0","type":"start"}',
  'not json at all',
  '{"test":{"id":1,"name":"loading test/a_test.dart"},"type":"testStart"}',
  '{"testID":1,"result":"success","skipped":false,"hidden":true,"type":"testDone"}',
  for (final (index, (name, result, :skipped)) in tests.indexed) ...[
    jsonEncode({
      'type': 'testStart',
      'test': {'id': index + 2, 'name': name},
    }),
    jsonEncode({
      'type': 'testDone',
      'testID': index + 2,
      'result': result,
      'skipped': skipped,
      'hidden': false,
    }),
  ],
].join('\n');

/// A digest of the model a run read, of the length `sdk/SPEC.md` section 11 writes.
const String _digest =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

void main() {
  test('reads each case of each capability from the reporter\'s events', () {
    final results = caseResults(
      _events([
        ('geo.a · first', 'success', skipped: false),
        ('geo.a · second', 'failure', skipped: false),
        ('geo.b · only', 'success', skipped: true),
        ('a unit test', 'success', skipped: false),
      ]),
    );
    expect(results, {
      'geo.a': [true, false],
      'geo.b': [false],
    });
  });

  test('a capability passes only where every case of every run passed', () {
    final merged = mergeResults([
      {
        'geo.a': [true],
        'map.b': [true],
      },
      {
        'map.b': [false],
      },
    ]);
    final report = conformanceReport(
      capabilities: const {
        'geo.a': 'geo',
        'map.b': 'map',
        'geo.c': 'geo',
        'studio.d': 'studio',
        'transport.browser.secret-key': 'transport',
      },
      registryVersion: 11,
      modelDigest: _digest,
      results: merged,
    );
    expect(report['capabilities'], {
      'geo.a': 'pass',
      'geo.c': 'fail',
      'map.b': 'fail',
      'studio.d': 'scoped',
      'transport.browser.secret-key': 'scoped',
    });
    expect(
      reportText(report),
      '{\n  "capabilities": {\n    "geo.a": "pass",\n    "geo.c": "fail",\n    "map.b": "fail",\n'
      '    "studio.d": "scoped",\n    "transport.browser.secret-key": "scoped"\n  },\n'
      '  "modelDigest": "$_digest",\n  "published": {},\n  "registryVersion": 11,\n'
      '  "sdk": "dart"\n}\n',
    );
  });

  test('a check names each capability that moved, and a report of another registry is none', () {
    final run = conformanceReport(
      capabilities: const {'geo.a': 'geo'},
      registryVersion: 11,
      modelDigest: _digest,
      results: const {
        'geo.a': [true],
      },
    );
    expect(reportDifferences(null, run), ['no report is written yet']);
    expect(
      reportDifferences({
        'registryVersion': 10,
        'capabilities': <String, Object?>{},
      }, run).single,
      contains('counts as no report at all'),
    );
    expect(
      reportDifferences({
        'registryVersion': 11,
        'modelDigest': _digest,
        'capabilities': {'geo.a': 'fail'},
      }, run),
      ['geo.a: fail written, pass now'],
    );
    expect(
      reportDifferences(
        jsonDecode(reportText(run)) as Map<String, Object?>,
        run,
      ),
      isEmpty,
    );
  });

  test('a check names a model digest that moved, and a report written before '
      'it held none', () {
    final run = conformanceReport(
      capabilities: const {'geo.a': 'geo'},
      registryVersion: 11,
      modelDigest: _digest,
      results: const {
        'geo.a': [true],
      },
    );
    expect(
      reportDifferences({
        'registryVersion': 11,
        'capabilities': {'geo.a': 'pass'},
      }, run),
      ['modelDigest: absent written, $_digest now'],
    );
    final other = 'f' * 64;
    expect(
      reportDifferences({
        'registryVersion': 11,
        'modelDigest': other,
        'capabilities': {'geo.a': 'pass'},
      }, run),
      ['modelDigest: $other written, $_digest now'],
    );
  });

  test('the published names are each Dart column\'s the baselines declare, in '
      'the registry\'s order, and an empty list where they declare none', () {
    final api = readDeclaredApi([
      '''
library package:mountaya_client/mountaya_client.dart
  final class ApiException implements Exception
    field int status
  final class BaseUrls
  function bool isApiException(Object? value)
''',
    ]);
    final published = publishedNames(const {
      'transport.errors.structural': [
        'isApiException',
        'Undeclared',
        'ApiException.status',
      ],
      'transport.base-urls': ['BaseUrls'],
      'geo.undeclared': ['Undeclared'],
      'geo.empty': [],
    }, api);
    expect(published, {
      'transport.errors.structural': ['isApiException', 'ApiException.status'],
      'transport.base-urls': ['BaseUrls'],
      'geo.undeclared': <String>[],
      'geo.empty': <String>[],
    });
    final report = conformanceReport(
      capabilities: const {'transport.base-urls': 'transport'},
      registryVersion: 11,
      modelDigest: _digest,
      results: const {
        'transport.base-urls': [true],
      },
      published: published,
    );
    expect(
      reportText(report),
      contains(
        '  "published": {\n    "geo.empty": [],\n    "geo.undeclared": [],\n'
        '    "transport.base-urls": [\n      "BaseUrls"\n    ],\n'
        '    "transport.errors.structural": [\n      "isApiException",\n'
        '      "ApiException.status"\n    ]\n  },\n',
      ),
    );
  });

  test('a check names each capability whose published names moved, and a '
      'report written before them holds none', () {
    final run = conformanceReport(
      capabilities: const {'geo.a': 'geo'},
      registryVersion: 11,
      modelDigest: _digest,
      results: const {
        'geo.a': [true],
      },
      published: const {
        'geo.a': ['haversineMeters', 'formatDistance'],
        'geo.b': [],
      },
    );
    expect(
      reportDifferences(
        jsonDecode(reportText(run)) as Map<String, Object?>,
        run,
      ),
      isEmpty,
    );
    expect(
      reportDifferences({
        'registryVersion': 11,
        'modelDigest': _digest,
        'capabilities': {'geo.a': 'pass'},
      }, run),
      [
        'published geo.a: absent written, [haversineMeters, formatDistance] now',
        'published geo.b: absent written, [] now',
      ],
    );
    expect(
      reportDifferences({
        'registryVersion': 11,
        'modelDigest': _digest,
        'capabilities': {'geo.a': 'pass'},
        'published': {
          'geo.a': ['formatDistance', 'haversineMeters'],
          'geo.b': <String>[],
          'geo.c': ['gone'],
        },
      }, run),
      [
        'published geo.a: [formatDistance, haversineMeters] written, '
            '[haversineMeters, formatDistance] now',
        'published geo.c: [gone] written, absent now',
      ],
    );
    final none = conformanceReport(
      capabilities: const {'geo.a': 'geo'},
      registryVersion: 11,
      modelDigest: _digest,
      results: const {
        'geo.a': [true],
      },
    );
    expect(
      reportDifferences({
        'registryVersion': 11,
        'modelDigest': _digest,
        'capabilities': {'geo.a': 'pass'},
      }, none),
      isEmpty,
      reason: 'a run naming none agrees with a report written before them',
    );
  });
}
