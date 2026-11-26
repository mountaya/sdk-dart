import 'dart_layout.dart';
import 'elements_table_exception.dart';
import 'table_reading.dart';

/// The words Dart reserves, which no token's member may be spelled as.
const Set<String> _reservedWords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'Function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'of',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};

/// The members `ElementTokens` holds of its own, which no token may be
/// spelled as.
const Set<String> _ownMembers = {
  'standard',
  'copyWith',
  'colorNamed',
  'shadowNamed',
  'dashNamed',
  'colorNames',
  'shadowNames',
  'dashNames',
  'hashCode',
  'runtimeType',
  'toString',
  'noSuchMethod',
};

/// One token of the tokens table, read and checked: its name, the member it is
/// printed as, and its light and dark values as the Dart that builds them.
final class TableToken {
  /// Creates the token [name], printed as [member].
  const TableToken({
    required this.name,
    required this.member,
    required this.light,
    required this.dark,
  });

  /// The name the table gives the token, `control-bg`.
  final String name;

  /// The member the token is printed as, `controlBg`.
  final String member;

  /// The Dart that builds the token's light value.
  final DartNode light;

  /// The Dart that builds the token's dark value, or `null` where the table
  /// states none.
  final DartNode? dark;
}

/// One measure of the tokens table's `layout`, read and checked: its name, the
/// member it is printed as, and its value, a count where its name ends in
/// `columns` and a length in logical pixels otherwise.
final class TableMeasure {
  /// Creates the measure [name], printed as [member].
  const TableMeasure({
    required this.name,
    required this.member,
    required this.value,
    required this.isCount,
  });

  /// The name the table gives the measure, `panel-width`.
  final String name;

  /// The member the measure is printed as, `panelWidth`.
  final String member;

  /// The measure's value.
  final num value;

  /// Whether the measure is a count of columns, a whole number above 0.
  final bool isCount;
}

/// The tokens table, `tokens.json`, read and checked: its colours, its shadows,
/// its dashes and its layout, each in the table's order.
final class TokensTable {
  TokensTable._(this.colors, this.shadows, this.dashes, this.layout);

  /// Reads [json], refusing a member the printer has no place for, a token
  /// with no light value or one spelled as another's member, a colour that is
  /// no `#rrggbb` at an opacity from 0 to 1, a shadow that is no list of
  /// colours, a dash that is no list of lengths from 0, and a measure that is
  /// no finite number, or a count of columns that is no whole number above 0.
  factory TokensTable.read(Object? json) {
    final members = tableMembers(
      json,
      'tokens.json',
      allowed: {'colors', 'shadows', 'dashes', 'layout'},
    );
    final taken = <String>{};
    List<TableToken> read(
      String group,
      DartNode Function(Object? json, String place) value,
    ) {
      final held = members[group];
      if (held == null) return const [];
      final tokens = tableMembers(held, 'tokens.json `$group`');
      return [
        for (final MapEntry(key: name, value: written) in tokens.entries)
          _token(group, name, written, value, taken),
      ];
    }

    return TokensTable._(
      read('colors', colorNode),
      read('shadows', (json, place) {
        if (json is! List<Object?> || json.isEmpty) {
          throw ElementsTableException(
            'sdk/elements/$place is no list of colours',
          );
        }
        return DartNode.group('[', [
          for (var index = 0; index < json.length; index++)
            DartEntry(colorNode(json[index], '$place [$index]')),
        ], ']');
      }),
      read('dashes', (json, place) {
        if (json is! List<Object?> || json.isEmpty) {
          throw ElementsTableException(
            'sdk/elements/$place is no list of lengths',
          );
        }
        return DartNode.group('[', [
          for (final length in json)
            if (length is num && length.isFinite && length >= 0)
              DartEntry(DartNode.atom(dartNumber(length)))
            else
              throw ElementsTableException(
                'sdk/elements/$place holds a length that is no number from 0',
              ),
        ], ']');
      }),
      _layout(members['layout'], taken),
    );
  }

  /// The colour tokens, in the table's order.
  final List<TableToken> colors;

  /// The shadow tokens, in the table's order.
  final List<TableToken> shadows;

  /// The dash tokens, in the table's order.
  final List<TableToken> dashes;

  /// The layout's measures, in the table's order.
  final List<TableMeasure> layout;

  /// The member each colour token is printed as, by the table's name.
  Map<String, String> get colorMembers => {
    for (final token in colors) token.name: token.member,
  };
}

List<TableMeasure> _layout(Object? json, Set<String> taken) {
  if (json == null) return const [];
  final measures = tableMembers(json, 'tokens.json `layout`');
  return [
    for (final MapEntry(key: name, value: value) in measures.entries)
      _measure(name, value, taken),
  ];
}

TableMeasure _measure(String name, Object? value, Set<String> taken) {
  final place = 'tokens.json `layout.$name`';
  final member = camelCase(name, place);
  if (!taken.add(member)) {
    throw ElementsTableException(
      'sdk/elements/$place prints as `$member`, which a token holds',
    );
  }
  final isCount = name.endsWith('columns');
  if (value is! num || !value.isFinite) {
    throw ElementsTableException('sdk/elements/$place is no finite number');
  }
  if (isCount && (value is! int || value <= 0)) {
    throw ElementsTableException(
      'sdk/elements/$place counts columns and is no whole number above 0',
    );
  }
  return TableMeasure(
    name: name,
    member: member,
    value: value,
    isCount: isCount,
  );
}

TableToken _token(
  String group,
  String name,
  Object? written,
  DartNode Function(Object? json, String place) value,
  Set<String> taken,
) {
  final place = 'tokens.json `$group.$name`';
  final schemes = tableMembers(written, place, allowed: {'light', 'dark'});
  final light = schemes['light'];
  if (light == null) {
    throw ElementsTableException('sdk/elements/$place states no light value');
  }
  final member = camelCase(name, place);
  if (!taken.add(member)) {
    throw ElementsTableException(
      'sdk/elements/$place prints as `$member`, which a token holds',
    );
  }
  final dark = schemes['dark'];
  return TableToken(
    name: name,
    member: member,
    light: value(light, '$place light'),
    dark: dark == null ? null : value(dark, '$place dark'),
  );
}

/// [name], a kebab-case name of the tokens table read at [place], spelled in
/// lower camel case, `control-bg` as `controlBg`, refusing a name that would be
/// no plain Dart member: a word that is no run of small ASCII letters and
/// digits, a member that opens with a digit, a reserved word, or a member
/// `ElementTokens` holds of its own.
String camelCase(String name, String place) {
  final words = name.split('-');
  final lower = words.every((word) => RegExp(r'^[a-z0-9]+$').hasMatch(word));
  final spelled = [
    words.first,
    for (final word in words.skip(1))
      '${word.substring(0, word.isEmpty ? 0 : 1).toUpperCase()}'
          '${word.isEmpty ? '' : word.substring(1)}',
  ].join();
  if (!lower ||
      RegExp('^[0-9]').hasMatch(spelled) ||
      _reservedWords.contains(spelled) ||
      _ownMembers.contains(spelled)) {
    throw ElementsTableException(
      'sdk/elements/$place names no Dart member in lower camel case',
    );
  }
  return spelled;
}

/// The Dart that builds the colour [json], `{hex, opacity?}`, read at [place],
/// refusing a member it has no place for, a `hex` that is no `#` and six
/// lowercase hexadecimal digits and an `opacity` that is no number from 0 to 1.
DartNode colorNode(Object? json, String place) {
  final members = tableMembers(json, place, allowed: {'hex', 'opacity'});
  return hexColorNode(members, place);
}

/// The Dart that builds the colour [members] state, read at [place].
DartNode hexColorNode(Map<String, Object?> members, String place) {
  final hex = members['hex'];
  if (hex is! String || !RegExp(r'^#[0-9a-f]{6}$').hasMatch(hex)) {
    throw ElementsTableException(
      'sdk/elements/$place holds no `hex` of six lowercase digits',
    );
  }
  final opacity = opacityOf(members, place);
  return DartNode.atom(
    opacity == null
        ? 'HexColor(hex: ${dartString(hex)})'
        : 'HexColor(hex: ${dartString(hex)}, opacity: ${dartNumber(opacity)})',
  );
}

/// The `opacity` [members] state, read at [place], or `null` where they state
/// none; refused where it is no number from 0 to 1.
num? opacityOf(Map<String, Object?> members, String place) {
  if (!members.containsKey('opacity')) return null;
  final opacity = members['opacity'];
  if (opacity is! num || !(opacity >= 0 && opacity <= 1)) {
    throw ElementsTableException(
      'sdk/elements/$place holds an `opacity` that is no number from 0 to 1',
    );
  }
  return opacity;
}
