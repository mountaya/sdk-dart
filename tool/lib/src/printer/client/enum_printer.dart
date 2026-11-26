import '../model/printer_error.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';

/// One value of an open vocabulary: the contract's name for it, or none where the contract gives
/// it no name.
typedef EnumValue = ({
  String? name,
  Object? value,
  String doc,
  String? deprecation,
});

/// How the contract names an enum's members, which decides how a member's words are read off its
/// name (sdk/SPEC.md section 9).
enum MemberNaming {
  /// The REST surfaces': `x-enum-varnames`, the type's name followed by the member's own words,
  /// each a capital or a digit and the lowercase letters and digits after it.
  varnames,

  /// The Data API's: the member's own name, its words joined by underscores.
  dataApi,
}

/// The names a printed enum keeps for itself: its wire value, the reading and writing every
/// printed type is coded by, and `values`, the list of every member a Dart `enum` publishes under
/// that name.
const Set<String> enumMembers = {'value', 'fromJson', 'toJson', 'values'};

/// The members a `String` answers, declared or inherited, as `dart:core` publishes them: an enum
/// over strings implements `String`, and no static member may share an instance member's name.
const Set<String> stringMembers = {
  'allMatches',
  'codeUnitAt',
  'codeUnits',
  'compareTo',
  'contains',
  'endsWith',
  'hashCode',
  'indexOf',
  'isEmpty',
  'isNotEmpty',
  'lastIndexOf',
  'length',
  'matchAsPrefix',
  'noSuchMethod',
  'padLeft',
  'padRight',
  'replaceAll',
  'replaceAllMapped',
  'replaceFirst',
  'replaceFirstMapped',
  'replaceRange',
  'runes',
  'runtimeType',
  'split',
  'splitMapJoin',
  'startsWith',
  'substring',
  'toLowerCase',
  'toString',
  'toUpperCase',
  'trim',
  'trimLeft',
  'trimRight',
};

/// The members an `int` answers, declared or inherited, as `dart:core` publishes them: an enum
/// over integers implements `int`, and no static member may share an instance member's name.
const Set<String> intMembers = {
  'abs',
  'bitLength',
  'ceil',
  'ceilToDouble',
  'clamp',
  'compareTo',
  'floor',
  'floorToDouble',
  'gcd',
  'hashCode',
  'isEven',
  'isFinite',
  'isInfinite',
  'isNaN',
  'isNegative',
  'isOdd',
  'modInverse',
  'modPow',
  'noSuchMethod',
  'oneBitCount',
  'remainder',
  'round',
  'roundToDouble',
  'runtimeType',
  'sign',
  'toDouble',
  'toInt',
  'toRadixString',
  'toSigned',
  'toString',
  'toStringAsExponential',
  'toStringAsFixed',
  'toStringAsPrecision',
  'toUnsigned',
  'trailingZeroBitCount',
  'truncate',
  'truncateToDouble',
};

final RegExp _ownWords = RegExp(r'^[A-Z0-9][a-z0-9]*([A-Z][a-z0-9]*)*$');
final RegExp _word = RegExp('[A-Z0-9][a-z0-9]*');
final RegExp _dataWord = RegExp(r'^[A-Za-z0-9]+$');
final RegExp _lastWord = RegExp(r'[A-Z][a-z0-9]*$');

/// The words [name], a member of the enum [type] the contract names by [naming], is printed under
/// (sdk/SPEC.md section 9): its `x-enum-varnames` name with its type's name taken off the front,
/// split before each capital (`TileSourceTypeRasterDem` leaves `Raster` and `Dem`), or its Data
/// API name split at each underscore (`HIKING_AND_TRAIL`).
///
/// A first word that starts with a digit keeps the last word of its type's name in front of it,
/// since no identifier starts with one: `UsageStatusClass2xx` leaves `Class` and `2xx`.
///
/// It refuses a name the rule reads no words off: an `x-enum-varnames` name that does not start
/// with its type's name or leaves no well-formed words after it, and a Data API name holding an
/// empty word or a character no identifier carries.
List<String> memberWords(String type, String name, MemberNaming naming) {
  final List<String> words;
  switch (naming) {
    case MemberNaming.varnames:
      if (!name.startsWith(type)) {
        throw PrinterError(
          "$type: `$name` does not start with its type's name, so no words name the member",
        );
      }
      final own = name.substring(type.length);
      if (!_ownWords.hasMatch(own)) {
        throw PrinterError(
          "$type: `$name` leaves `$own` after its type's name, which is no words: each is a "
          'capital or a digit followed by lowercase letters and digits',
        );
      }
      words = [for (final match in _word.allMatches(own)) match[0] ?? ''];
    case MemberNaming.dataApi:
      words = name.split('_');
      if (!words.every(_dataWord.hasMatch)) {
        throw PrinterError(
          '$type: `$name` holds an empty word or a character no identifier carries',
        );
      }
  }
  if (words.first.startsWith(RegExp('[0-9]'))) {
    return [_lastWord.firstMatch(type)?[0] ?? type, ...words];
  }
  return words;
}

/// [words] as Dart spells a member: in lowerCamelCase, and a name Dart reserves taking a trailing
/// `_`, as `dart:io` spells `HttpStatus.continue_`.
String memberName(List<String> words) {
  final name = [
    for (final (index, word) in words.indexed)
      index == 0 ? word.toLowerCase() : DartText.upperFirst(word.toLowerCase()),
  ].join();
  return DartText.reservedWords.contains(name) ? '${name}_' : name;
}

/// The names [type]'s members are printed under, from the contract's [names] in its order, each
/// [memberName] of its [memberWords].
///
/// It refuses a member Dart cannot spell, two members printed alike, and a member printed as a
/// name the type answers itself: its own name, [enumMembers], the members of its wire type,
/// [stringMembers] or [intMembers] where it is [integer], and a prefix the printed file reads.
/// Each refusal names the contract's members it is about.
List<String> memberNames(
  String type,
  List<String> names,
  MemberNaming naming, {
  required bool integer,
}) {
  final answered = {
    type,
    ...enumMembers,
    ...integer ? intMembers : stringMembers,
    ...Prefixed.names,
  };
  final printedFrom = <String, String>{};
  final members = <String>[];
  for (final name in names) {
    final member = memberName(memberWords(type, name, naming));
    if (!DartText.isMemberName(member)) {
      throw PrinterError(
        '$type: `$name` is printed as `$member`, which is no name Dart can spell',
      );
    }
    if (answered.contains(member)) {
      throw PrinterError(
        '$type: `$name` is printed as `$member`, a name the type answers itself',
      );
    }
    if (printedFrom[member] case final other?) {
      throw PrinterError(
        '$type: `$other` and `$name` are both printed as `$member`',
      );
    }
    printedFrom[member] = name;
    members.add(member);
  }
  return members;
}

/// Prints an open vocabulary: an `extension type` over the wire's own type, a `static const` per
/// value the contract names, each named by its words as the contract's [naming] reads them, so a
/// value this build has never seen decodes as itself and a member the contract adds breaks no
/// consumer's `switch` (SPEC.md section 3).
void printEnum(
  DartFile file, {
  required String name,
  required String doc,
  required bool integer,
  required List<EnumValue> values,
  MemberNaming naming = MemberNaming.varnames,
}) {
  final w = file.writer;
  final c = file.core;
  final wireType = c(integer ? 'int' : 'String');
  final named = [
    for (final value in values)
      if (value.name case final contract?) (contract: contract, value: value),
  ];
  final members = memberNames(
    name,
    [for (final (:contract, value: _) in named) contract],
    naming,
    integer: integer,
  );
  final unnamed = [
    for (final value in values)
      if (value.name == null) '`${value.value}`',
  ];
  final open = StringBuffer(
    'It is open: a value this build has never seen decodes as itself, and ',
  );
  if (named.isNotEmpty) {
    open.write('the constants below are the values the contract names today. ');
  } else {
    open.write(
      'the values the contract names today, which it gives no name a constant '
      'could take, are ${unnamed.join(', ')}. ',
    );
  }
  open.write(
    'It is an extension type, erased at run time, so `is` cannot tell it from '
    '${integer ? 'an `int`' : 'a `String`'}: compare values.',
  );
  w.doc('$doc\n\n$open');
  w.header('extension type const $name($wireType value)', ' implements $wireType', () {
    for (final (index, (contract: _, :value)) in named.indexed) {
      final member = members[index];
      final literal = switch (value.value) {
        final String text when !integer => DartText.literal(text),
        final int number when integer => '$number',
        final double number
            when integer && number == number.truncateToDouble() =>
          '${number.toInt()}',
        final other => throw PrinterError(
          '$name.$member: `$other` is not a value of its type',
        ),
      };
      w.doc(value.doc);
      if (value.deprecation case final message?) {
        w.line('@${c('Deprecated')}(${DartText.literal(message)})');
      }
      w.assignment('static const $name $member', Call(name, [Atom(literal)]));
      w.line();
    }
    w.doc(
      'Reads ${DartText.article(name)} `$name` from its wire value, which may be one this build '
      'has never seen.',
    );
    w.signature(
      'static $name fromJson',
      ['${c('Object')}? json'],
      body: Call(name, [
        Call(file.wire(integer ? 'integer' : 'string'), const [Atom('json')]),
      ]),
    );
  });
}
