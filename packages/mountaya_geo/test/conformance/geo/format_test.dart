import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json, String key) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('`$key` is no number: $json'),
};

double? _numberOrNull(Object? json, String key) => switch (json) {
  null => null,
  final num value => value.toDouble(),
  _ => fail('`$key` is no number: $json'),
};

String _text(Object? json, String key) => switch (json) {
  final String value => value,
  _ => fail('`$key` is no text: $json'),
};

Map<String, Object?> _object(Object? json, String key) => switch (json) {
  final Map<String, Object?> value => value,
  _ => fail('`$key` is no object: $json'),
};

List<double> _position(Object? json) => switch (json) {
  final List<Object?> values => [
    for (final value in values) _number(value, 'position'),
  ],
  _ => fail('`position` is no array: $json'),
};

void main() {
  conformance('geo.format.lnglat', (c) {
    expectAgrees(formatLngLat(_position(c.inputMap['position'])), c.expect);
  });

  conformance('geo.format.locale-services', (c) {
    final input = c.inputMap;
    final locale = _text(input['locale'], 'locale');
    final options = switch (input['options']) {
      null => const <String, Object?>{},
      final Object written => _object(written, 'options'),
    };
    final String? text;
    switch (_text(input['kind'], 'kind')) {
      case 'number':
        final unknown = options.keys.where(
          (key) => key != 'maximumFractionDigits',
        );
        if (unknown.isNotEmpty) {
          fail('the runner knows no number option $unknown');
        }
        final value = _number(input['value'], 'value');
        text = switch (options['maximumFractionDigits']) {
          null => formatNumber(value, locale),
          final Object digits => formatNumber(
            value,
            locale,
            maximumFractionDigits: _number(
              digits,
              'maximumFractionDigits',
            ).toInt(),
          ),
        };
      case 'dateTime':
        // A case states the length of its date, of its time of day or of
        // both by name, each one of the locale's own styles, and its instant
        // and its zone where it names them; the fixture's constants give the
        // instant and the zone every other case writes.
        if (options.isNotEmpty) {
          fail(
            'a date and a time state their lengths as `dateLength` and '
            '`timeLength`, never as $options',
          );
        }
        final dateLength = switch (input['dateLength']) {
          null => null,
          final Object written =>
            DateLength.values
                    .where(
                      (length) => length.name == _text(written, 'dateLength'),
                    )
                    .firstOrNull ??
                fail('`$written` is no date length'),
        };
        final timeLength = switch (input['timeLength']) {
          null => null,
          final Object written =>
            TimeLength.values
                    .where(
                      (length) => length.name == _text(written, 'timeLength'),
                    )
                    .firstOrNull ??
                fail('`$written` is no time length'),
        };
        if (dateLength == null && timeLength == null) {
          fail('a date-time case names a date length, a time length or both');
        }
        final constants = _object(c.fixture.constants, 'constants');
        final zone = _text(
          input['timeZone'] ?? constants['timeZone'],
          'timeZone',
        );
        final instant = DateTime.parse(
          _text(input['instant'] ?? constants['referenceDate'], 'instant'),
        );
        text = formatDateTime(
          instant,
          locale,
          zone,
          dateLength: dateLength,
          timeLength: timeLength,
        );
      case final other:
        fail('`$other` is no kind the runner knows');
    }
    expectAgrees(text, c.expect);
  });

  conformance('geo.format.altitude-range', (c) {
    if (c.fixture.constants?['rangePatterns'] case final Object declared) {
      _holdRangePatterns(_object(declared, 'rangePatterns'));
    }
    final input = c.inputMap;
    final units = _object(input['units'], 'units');
    final text = formatAltitudeRange(
      _numberOrNull(input['min'], 'min'),
      _numberOrNull(input['max'], 'max'),
      UnitPreferences(
        language: _text(units['language'], 'language'),
        length: UnitLength(_text(units['length'], 'length')),
      ),
    );
    expectAgrees(text, c.expect);
  });
}

/// Holds the declared `rangePatterns` to what the published formatter writes,
/// language by language: a range of 100 to 200 m, and of 100 to 100 m, which
/// reads approximately, each in the language's own meter pattern, read off an
/// elevation of 100 m, numbers every language writes alike.
void _holdRangePatterns(Map<String, Object?> declared) {
  for (final MapEntry(key: language, value: row) in declared.entries) {
    final patterns = _object(row, 'rangePatterns.$language');
    final units = UnitPreferences(
      language: language,
      length: UnitLength.metric,
    );
    final meter = formatElevation(100, units);
    String inMeters(String text) => meter.replaceFirst('100', text);
    expect(
      formatAltitudeRange(100, 200, units),
      inMeters(
        _text(
          patterns['range'],
          'range',
        ).replaceAll('{0}', '100').replaceAll('{1}', '200'),
      ),
      reason: 'the declared range pattern of `$language`',
    );
    expect(
      formatAltitudeRange(100, 100, units),
      inMeters(
        _text(
          patterns['approximately'],
          'approximately',
        ).replaceAll('{0}', '100'),
      ),
      reason: 'the declared approximately pattern of `$language`',
    );
  }
}
