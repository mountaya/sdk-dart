import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  test(
    'a token changed on a copy leaves every other as the table states it',
    () {
      const mine = ThemeToken(light: HexColor(hex: '#000000'));
      final tokens = ElementTokens.standard.copyWith(controlBg: mine);

      expect(tokens.controlBg, mine);
      expect(tokens.accent, ElementTokens.standard.accent);
      expect(tokens, isNot(ElementTokens.standard));
      expect(ElementTokens.standard.copyWith(), ElementTokens.standard);
      expect(
        ElementTokens.standard.copyWith().hashCode,
        ElementTokens.standard.hashCode,
      );
      expect(themeTokenValue(tokens.controlBg, ThemeScheme.dark), mine.light);
    },
  );

  test('a token is read by the name the table gives it', () {
    const standard = ElementTokens.standard;

    expect(standard.colorNamed('control-bg'), standard.controlBg);
    expect(standard.shadowNamed('control-shadow'), standard.controlShadow);
    expect(
      standard.dashNamed('profile-cursor-dash'),
      standard.profileCursorDash,
    );
    expect(standard.colorNamed('control-shadow'), isNull);
    expect(standard.colorNamed('controlBg'), isNull);
  });

  test("every token is the table's light and dark and no other is printed", () {
    final table = _table('tokens.json');
    if (table == null) return markTestSkipped(_absent);
    final colors = table['colors'] as Map<String, Object?>;
    final shadows = table['shadows'] as Map<String, Object?>;
    final dashes = table['dashes'] as Map<String, Object?>;
    const standard = ElementTokens.standard;

    expect(ElementTokens.colorNames, colors.keys.toList());
    expect(ElementTokens.shadowNames, shadows.keys.toList());
    expect(ElementTokens.dashNames, dashes.keys.toList());
    for (final MapEntry(key: name, value: written) in colors.entries) {
      final schemes = written as Map<String, Object?>;
      final token = standard.colorNamed(name) ?? fail('no colour `$name`');
      expect(token.light, _color(schemes['light']), reason: name);
      expect(token.dark, _colorOrNull(schemes['dark']), reason: name);
    }
    for (final MapEntry(key: name, value: written) in shadows.entries) {
      final schemes = written as Map<String, Object?>;
      final token = standard.shadowNamed(name) ?? fail('no shadow `$name`');
      expect(token.light, _colors(schemes['light']), reason: name);
      expect(token.dark, _colorsOrNull(schemes['dark']), reason: name);
    }
    for (final MapEntry(key: name, value: written) in dashes.entries) {
      final schemes = written as Map<String, Object?>;
      final token = standard.dashNamed(name) ?? fail('no dash `$name`');
      expectAgrees(token.light, schemes['light'], reason: name);
      expectAgrees(token.dark, schemes['dark'], reason: name);
    }
  });
}

HexColor _color(Object? json) {
  final color = json as Map<String, Object?>;
  final opacity = color['opacity'] as num?;
  return HexColor(
    hex: color['hex'] as String,
    opacity: opacity?.toDouble() ?? 1,
  );
}

HexColor? _colorOrNull(Object? json) => json == null ? null : _color(json);

List<HexColor> _colors(Object? json) => [
  for (final color in json as List<Object?>) _color(color),
];

List<HexColor>? _colorsOrNull(Object? json) =>
    json == null ? null : _colors(json);

/// The table `sdk/elements/[file]` of the contract checkout, or `null` where
/// none is found, which a run that requires the checkout refuses.
Map<String, Object?>? _table(String file) {
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    if (ContractCheckout.isRequired) fail('the schemas checkout is absent');
    return null;
  }
  final separator = Platform.pathSeparator;
  final path = '${checkout.sdk}${separator}elements$separator$file';
  return jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
}

/// The reason a test that reads a table is skipped where no checkout is found.
const String _absent = 'the schemas checkout is absent';
