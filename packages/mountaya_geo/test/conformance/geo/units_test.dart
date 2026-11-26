import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json, String key) => switch (json) {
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

/// Holds every constant the fixture declares to the value the rules state for
/// it, so a factor the rules use is the factor the fixture declares.
void _holdDeclaredConstants(FixtureCase c, Map<String, double> stated) {
  final declared = c.fixture.constants ?? const <String, Object?>{};
  for (final MapEntry(:key, :value) in declared.entries) {
    final rule = stated[key];
    if (rule == null) fail('the runner holds no rule to the constant `$key`');
    expectAgrees(
      rule,
      value,
      tolerance: c.fixture.tolerance,
      reason: 'constant $key',
    );
  }
}

T _unit<T extends Enum>(List<T> values, String id, String Function(T) idOf) {
  for (final value in values) {
    if (idOf(value) == id) return value;
  }
  fail('no unit of the quantity is called `$id`');
}

Map<String, double> get _unitConstants => {
  'bitsPerByte': convertDataSize(1, DataSizeUnit.byte, DataSizeUnit.bit),
  'bitsPerKilobit': convertDataSize(1, DataSizeUnit.kilobit, DataSizeUnit.bit),
  'bitsPerMegabit': convertDataSize(1, DataSizeUnit.megabit, DataSizeUnit.bit),
  'bytesPerKibibyte': convertDataSize(
    1,
    DataSizeUnit.kibibyte,
    DataSizeUnit.byte,
  ),
  'degreesPerRadian': convertAngle(1, AngleUnit.radian, AngleUnit.degree),
  'fahrenheitOffset': convertTemperature(
    0,
    TemperatureUnit.celsius,
    TemperatureUnit.fahrenheit,
  ),
  'fahrenheitPerCelsius':
      (convertTemperature(
            100,
            TemperatureUnit.celsius,
            TemperatureUnit.fahrenheit,
          ) -
          convertTemperature(
            0,
            TemperatureUnit.celsius,
            TemperatureUnit.fahrenheit,
          )) /
      100,
  'hoursPerDay': convertDuration(1, DurationUnit.day, DurationUnit.hour),
  'kibibytesPerMebibyte': convertDataSize(
    1,
    DataSizeUnit.mebibyte,
    DataSizeUnit.kibibyte,
  ),
  'metersPerCentimeter': convertLength(
    1,
    LengthUnit.centimeter,
    LengthUnit.meter,
  ),
  'metersPerFoot': convertLength(1, LengthUnit.foot, LengthUnit.meter),
  'metersPerInch': convertLength(1, LengthUnit.inch, LengthUnit.meter),
  'metersPerKilometer': convertLength(
    1,
    LengthUnit.kilometer,
    LengthUnit.meter,
  ),
  'metersPerMile': convertLength(1, LengthUnit.mile, LengthUnit.meter),
  'millisecondsPerSecond': convertDuration(
    1,
    DurationUnit.second,
    DurationUnit.millisecond,
  ),
  'minutesPerHour': convertDuration(1, DurationUnit.hour, DurationUnit.minute),
  'percentPerRatio': convertProportion(
    1,
    ProportionUnit.ratio,
    ProportionUnit.percent,
  ),
  'secondsPerHour': convertDuration(1, DurationUnit.hour, DurationUnit.second),
  'secondsPerMinute': convertDuration(
    1,
    DurationUnit.minute,
    DurationUnit.second,
  ),
};

UnitPreferences _preferences(Object? json) {
  final written = _object(json, 'preferences');
  return UnitPreferences(
    language: _text(written['language'], 'language'),
    length: UnitLength(_text(written['length'], 'length')),
    pace: UnitPace(_text(written['pace'], 'pace')),
    slope: UnitSlope(_text(written['slope'], 'slope')),
    temperature: UnitTemperature(_text(written['temperature'], 'temperature')),
  );
}

Map<String, Object?> _preferencesWritten(UnitPreferences preferences) => {
  'language': preferences.language,
  'length': preferences.length,
  'pace': preferences.pace,
  'slope': preferences.slope,
  'temperature': preferences.temperature,
};

Map<String, Object?> _choiceWritten(PreferenceChoice choice) => {
  'field': choice.field.id,
  'options': [
    for (final option in choice.options)
      {
        'checked': option.isChecked,
        'label': switch (option.label) {
          PreferenceLabel(word: final String word) => {
            'word': 'preferences.$word',
          },
          PreferenceLabel(name: final String name) => {'name': name},
          _ => fail('a label states neither a word nor a name'),
        },
        'value': option.value.id,
      },
  ],
};

void main() {
  conformance('geo.units.convert', (c) {
    _holdDeclaredConstants(c, _unitConstants);
    final input = c.inputMap;
    final value = _number(input['value'], 'value');
    final from = _text(input['from'], 'from');
    final to = _text(input['to'], 'to');
    final converted = switch (_text(input['quantity'], 'quantity')) {
      'length' => convertLength(
        value,
        _unit(LengthUnit.values, from, (u) => u.id),
        _unit(LengthUnit.values, to, (u) => u.id),
      ),
      'speed' => convertSpeed(
        value,
        _unit(SpeedUnit.values, from, (u) => u.id),
        _unit(SpeedUnit.values, to, (u) => u.id),
      ),
      'duration' => convertDuration(
        value,
        _unit(DurationUnit.values, from, (u) => u.id),
        _unit(DurationUnit.values, to, (u) => u.id),
      ),
      'temperature' => convertTemperature(
        value,
        _unit(TemperatureUnit.values, from, (u) => u.id),
        _unit(TemperatureUnit.values, to, (u) => u.id),
      ),
      'angle' => convertAngle(
        value,
        _unit(AngleUnit.values, from, (u) => u.id),
        _unit(AngleUnit.values, to, (u) => u.id),
      ),
      'data' => convertDataSize(
        value,
        _unit(DataSizeUnit.values, from, (u) => u.id),
        _unit(DataSizeUnit.values, to, (u) => u.id),
      ),
      'proportion' => convertProportion(
        value,
        _unit(ProportionUnit.values, from, (u) => u.id),
        _unit(ProportionUnit.values, to, (u) => u.id),
      ),
      final other => fail('no quantity is called `$other`'),
    };
    expectAgrees(converted, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.units.slope', (c) {
    _holdDeclaredConstants(c, {
      'degreesPerRadian': convertAngle(1, AngleUnit.radian, AngleUnit.degree),
      'percentPerRatio': convertSlope(1, SlopeUnit.ratio, SlopeUnit.percentage),
    });
    final input = c.inputMap;
    final converted = convertSlope(
      _number(input['value'], 'value'),
      _unit(SlopeUnit.values, _text(input['from'], 'from'), (u) => u.id),
      _unit(SlopeUnit.values, _text(input['to'], 'to'), (u) => u.id),
    );
    expectAgrees(converted, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.units.preference-choices', (c) {
    _holdDeclaredConstants(c, const {});
    final input = c.inputMap;
    final preferences = _preferences(input['preferences']);
    final PreferencePress? pressed;
    if (input['press'] case final Object press) {
      final written = _object(press, 'press');
      final fieldId = _text(written['field'], 'field');
      final field = _unit(PreferenceField.values, fieldId, (f) => f.id);
      pressed = preferencePress(
        preferences,
        PreferenceValue(field: field, id: _text(written['value'], 'value')),
      );
    } else {
      pressed = null;
    }
    expectAgrees({
      'choices': [
        for (final choice in preferenceChoices(preferences))
          _choiceWritten(choice),
      ],
      'relabel': pressed?.relabel,
      'reported': switch (pressed) {
        final PreferencePress press => _preferencesWritten(press.next),
        null => null,
      },
    }, c.expect);
  });
}
