import 'dart_layout.dart';
import 'printed_header.dart';
import 'tokens_table.dart';

/// `element_tokens.dart`, which prints the tokens table whole as
/// `ElementTokens`, each token a member spelled in lower camel case.
String printElementTokens(TokensTable table, {required String digest}) {
  final groups = [
    (table.colors, 'ThemeToken<HexColor>', 'color'),
    (table.shadows, 'ThemeToken<List<HexColor>>', 'shadow'),
    (table.dashes, 'ThemeToken<List<double>>', 'dash'),
  ];
  final all = [for (final (tokens, _, _) in groups) ...tokens];
  final lines = <String>[
    ...printedHeader('tokens.json', digest: digest),
    '',
    "import '../style/contracts/hex_color.dart';",
    "import '../style/contracts/theme_token.dart';",
    '',
    ...docLines(
      'Every colour, shadow and dash the elements are drawn with, as the '
      "contract's tokens table names them, each spelled in lower camel case: "
      '`control-bg` is `controlBg`. The sizes, the radii, the fonts and the '
      "geometry of the shadows are each platform's own and are not here."
      '\n\n'
      'A consumer restyles the elements by copying [standard], every token as '
      'the table states it, with the tokens it changes through [copyWith]. Its '
      'constructor is private, so a token the contract adds breaks no caller. '
      'Two are equal where every token is.',
    ),
    'final class ElementTokens {',
    ...layOut(
      DartNode.group('ElementTokens._({', [
        for (final token in all)
          DartEntry(DartNode.atom('required this.${token.member}')),
      ], '})'),
      indent: 2,
      lead: 'const ',
      tail: ';',
    ),
    '',
    ...docLines(
      "Every token as the contract's tokens table states it.",
      indent: 2,
    ),
    ...layOut(
      DartNode.group('ElementTokens._(', [
        for (final token in all)
          DartEntry(_standard(token), lead: '${token.member}: '),
      ], ')'),
      indent: 2,
      lead: 'static const ElementTokens standard = ',
      tail: ';',
    ),
  ];
  for (final (tokens, _, kind) in groups) {
    lines
      ..add('')
      ..addAll(
        docLines(
          'The name the tokens table gives each ${_word(kind)} token, in its '
          'order.',
          indent: 2,
        ),
      )
      ..addAll(
        layOut(
          DartNode.group('[', [
            for (final token in tokens)
              DartEntry(DartNode.atom(dartString(token.name))),
          ], ']'),
          indent: 2,
          lead: 'static const List<String> ${kind}Names = ',
          tail: ';',
        ),
      );
  }
  for (final (tokens, type, kind) in groups) {
    for (final token in tokens) {
      lines
        ..add('')
        ..addAll(docLines(_described(kind, token.name), indent: 2))
        ..add('  final $type ${token.member};');
    }
  }
  lines
    ..add('')
    ..addAll(
      docLines(
        'These tokens with each token given in place of its own, every other '
        'kept.',
        indent: 2,
      ),
    )
    ..addAll(
      _arrow(
        DartNode.group('copyWith({', [
          for (final (tokens, type, _) in groups)
            for (final token in tokens)
              DartEntry(DartNode.atom('$type? ${token.member}')),
        ], '})'),
        DartNode.group('ElementTokens._(', [
          for (final token in all)
            DartEntry(
              DartNode.atom('${token.member} ?? this.${token.member}'),
              lead: '${token.member}: ',
            ),
        ], ')'),
        'ElementTokens ',
      ),
    );
  for (final (tokens, type, kind) in groups) {
    lines
      ..add('')
      ..addAll(
        docLines(
          'The ${_word(kind)} token the tokens table names [name], or `null` '
          'where it names no ${_word(kind)}.',
          indent: 2,
        ),
      )
      ..addAll(_named(tokens, type, kind));
  }
  lines
    ..add('')
    ..add('  @override')
    ..addAll(_equality(all))
    ..add('')
    ..add('  @override')
    ..addAll(
      layOut(
        DartNode.group('Object.hashAll([', [
          for (final token in all) DartEntry(DartNode.atom(token.member)),
        ], '])'),
        indent: 2,
        lead: 'int get hashCode => ',
        tail: ';',
      ),
    )
    ..add('')
    ..add('  @override')
    ..addAll(_toString(all))
    ..add('}');
  return '${lines.join('\n')}\n';
}

DartNode _standard(TableToken token) => DartNode.group('ThemeToken(', [
  DartEntry(token.light, lead: 'light: '),
  if (token.dark case final dark?) DartEntry(dark, lead: 'dark: '),
], ')');

String _described(String kind, String name) => switch (kind) {
  'color' => 'The colour token `$name`.',
  'shadow' =>
    "The shadow token `$name`: each layer's colour, in drawing order.",
  _ => 'The dash token `$name`: lengths, alternately drawn and skipped.',
};

/// A method declared by [signature] whose body is the expression [body], laid
/// out as `dart format` lays out `=>`: the signature split where it does not
/// fit, and the body after the arrow.
List<String> _arrow(DartNode signature, DartNode body, String returns) {
  final head = layOut(signature, indent: 2, lead: returns, tail: ' => ');
  final last = head.removeLast();
  return [
    ...head,
    ...layOut(body, lead: last.trimLeft(), indent: 2, tail: ';'),
  ];
}

/// `colorNamed`, `shadowNamed` or `dashNamed`, a switch over the table's names.
List<String> _named(List<TableToken> tokens, String type, String kind) {
  final head = '  $type? ${kind}Named(String name) => switch (name) {';
  if (tokens.isEmpty) {
    return ['  $type? ${kind}Named(String name) => null;'];
  }
  final cases = [
    for (final token in tokens) '${dartString(token.name)} => ${token.member}',
    '_ => null',
  ];
  final flat = '$head${cases.join(', ')}};';
  if (flat.length <= pageWidth) return [flat];
  return [
    head,
    for (final token in tokens)
      '    ${dartString(token.name)} => ${token.member},',
    '    _ => null,',
    '  };',
  ];
}

/// `==`, every token compared after an identity check, so tokens compared with themselves, as a
/// rebuild compares unchanged ones, read none of them; laid out as `dart format` lays it out.
List<String> _equality(List<TableToken> all) {
  const head = '  bool operator ==(Object other) =>';
  const identity = 'identical(this, other) ||';
  final terms = [
    'other is ElementTokens',
    for (final token in all) 'other.${token.member} == ${token.member}',
  ];
  final compared = terms.length == 1 ? terms.single : '(${terms.join(' && ')})';
  final flat = '$head $identity $compared;';
  if (flat.length <= pageWidth) return [flat];
  final moved = '      $identity $compared;';
  if (moved.length <= pageWidth) return [head, moved];
  final grouped = '      $compared;';
  if (grouped.length <= pageWidth || terms.length == 1) {
    return [head, '      $identity', grouped];
  }
  return [
    head,
    '      $identity',
    for (var index = 0; index < terms.length; index++)
      switch (index) {
        0 => '      (${terms[index]} &&',
        _ when index == terms.length - 1 => '          ${terms[index]});',
        _ => '          ${terms[index]} &&',
      },
  ];
}

List<String> _toString(List<TableToken> all) {
  final body = [for (final token in all) '${token.member}: \$${token.member}']
      .join(', ');
  final literal = "'ElementTokens($body)'";
  final flat = '  String toString() => $literal;';
  if (flat.length <= pageWidth) return [flat];
  return ['  String toString() =>', '      $literal;'];
}

/// The word a kind of token is written with in documentation.
String _word(String kind) => kind == 'color' ? 'colour' : kind;

/// `element_layout.dart`, which prints the tokens table's `layout` as
/// `ElementLayout`, each measure a constant spelled in lower camel case: a
/// count of columns as an `int` and a length as a `double`.
String printElementLayout(TokensTable table, {required String digest}) {
  final lines = <String>[
    ...printedHeader('tokens.json', digest: digest),
    '',
    ...docLines(
      'The measures the elements are laid out by, as the `layout` of the '
      "contract's tokens table names them, each spelled in lower camel case: "
      '`panel-width` is `panelWidth`. A length is in logical pixels and a '
      'count of columns a whole number, and each reads alike in both schemes. '
      "Every other size, radius, font, padding and shadow offset is the "
      "platform's own.",
    ),
    'abstract final class ElementLayout {',
  ];
  for (final (index, measure) in table.layout.indexed) {
    if (index > 0) lines.add('');
    lines
      ..addAll(
        docLines(
          measure.isCount
              ? 'The layout token `${measure.name}`: a count of columns.'
              : 'The layout token `${measure.name}`, in logical pixels.',
          indent: 2,
        ),
      )
      ..add(
        measure.isCount
            ? '  static const int ${measure.member} = ${measure.value};'
            : '  static const double ${measure.member} = '
                  '${dartNumber(measure.value)};',
      );
  }
  lines.add('}');
  return '${lines.join('\n')}\n';
}
