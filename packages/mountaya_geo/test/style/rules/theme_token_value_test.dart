import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.style.theme-tokens` states a consumer's value as one value; these hold
/// how a consumer states one here, as `CONTRACT-GAPS.md` answers it: the token
/// set whole on a copy of `ElementTokens.standard`.
void main() {
  test('a token set on a copy with a light value alone stands in both '
      'schemes', () {
    final tokens = ElementTokens.standard.copyWith(
      controlBg: const ThemeToken(light: HexColor(hex: '#000000')),
    );
    expect(
      themeTokenValue(tokens.controlBg, ThemeScheme.light),
      const HexColor(hex: '#000000'),
    );
    expect(
      themeTokenValue(tokens.controlBg, ThemeScheme.dark),
      const HexColor(hex: '#000000'),
    );
    expect(tokens.accent, ElementTokens.standard.accent);
  });

  test('a token set on a copy stating a dark value too reads a value per '
      'scheme', () {
    final tokens = ElementTokens.standard.copyWith(
      controlBg: const ThemeToken(
        light: HexColor(hex: '#000000'),
        dark: HexColor(hex: '#ffffff'),
      ),
    );
    expect(
      themeTokenValue(tokens.controlBg, ThemeScheme.light),
      const HexColor(hex: '#000000'),
    );
    expect(
      themeTokenValue(tokens.controlBg, ThemeScheme.dark),
      const HexColor(hex: '#ffffff'),
    );
  });
}
