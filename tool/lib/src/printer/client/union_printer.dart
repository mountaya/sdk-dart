import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'object_printer.dart';
import 'shape.dart';

/// Prints a discriminated union: an abstract class each member component implements, never
/// `sealed`, read by its discriminator, with [unknown] holding an object of a member this build
/// has never seen (SPEC.md section 3).
void printUnion(
  DartFile file, {
  required String name,
  required String doc,
  required String discriminator,
  required List<({String value, String type})> members,
  required String unknown,
}) {
  final w = file.writer;
  final c = file.core;
  final map = '${c('Map')}<${c('String')}, ${c('Object')}?>';
  w.doc(
    '$doc\n\nEach member names itself by its `$discriminator`. A member this build '
    'has never seen decodes as `$unknown`, holding the object that arrived, so a '
    'member the contract adds decodes in a build made before it and breaks no '
    '`switch`.',
  );
  w.block('abstract class $name {', () {
    w.doc('The JSON object the contract describes.');
    w.line('$map toJson();');
    w.line();
    w.doc(
      'Reads the member the object\'s `$discriminator` names, or '
      '${DartText.article(unknown)} `$unknown` for '
      'one this build has never seen.',
    );
    w.method('static $name fromJson', ['${c('Object')}? json'], () {
      w.line('final map = ${file.wire('object')}(json);');
      w.line('return switch (map[${DartText.literal(discriminator)}]) {');
      w.nested(() {
        for (final member in members) {
          w.arm(
            DartText.literal(member.value),
            Call('${member.type}.fromJson', const [Atom('map')]),
          );
        }
        w.line('_ => $unknown(map),');
      });
      w.line('};');
    });
  });
}

/// Prints the member of a union holding what arrived where no member reads it: an object, for a
/// discriminated union, and any value for a union with no discriminator.
void printUnknown(
  DartFile file, {
  required String name,
  required String union,
  required bool object,
}) {
  final w = file.writer;
  final c = file.core;
  final type = object
      ? '${c('Map')}<${c('String')}, ${c('Object')}?>'
      : '${c('Object')}?';
  w.doc(
    '${DartText.upperFirst(DartText.article(union))} `$union` this build cannot read as any '
    'member it knows, holding what '
    'arrived, which it writes back as it is.',
  );
  w.header('final class $name', ' implements $union', () {
    w.doc('Holds [json], what arrived.');
    w.line('const $name(this.json);');
    w.line();
    w.doc('What arrived.');
    w.field(type, 'json');
    w.line();
    w.line('@${c('override')}');
    w.signature('$type toJson', const [], body: const Atom('json'));
    w.line();
    equality(file, name, [(name: 'json', deep: true)]);
  });
}

/// Prints a union the contract writes inline with no discriminator: an abstract class with a
/// member wrapping each type it may be, read by trying them in the contract's order, the first
/// that reads winning, and [unknown] holding a value none reads.
void printInlineUnion(
  DartFile file, {
  required String name,
  required String doc,
  required List<({String member, Shape shape, bool nullable})> members,
  required String unknown,
}) {
  final w = file.writer;
  final c = file.core;
  w.doc(
    '$doc\n\nIt is read by trying each member in the contract\'s order, the first '
    'that reads winning, and a value none reads decodes as `$unknown`, holding '
    'what arrived.',
  );
  w.block('abstract class $name {', () {
    w.doc('The value as its wire JSON.');
    w.line('${c('Object')}? toJson();');
    w.line();
    w.doc(
      'Reads the first member the value is, or ${DartText.article(unknown)} `$unknown` where '
      'none is.',
    );
    final attempt = file.wire('attempt');
    w.signature(
      'static $name fromJson',
      ['${c('Object')}? json'],
      body: Chain('??', [
        for (final member in members)
          Call('$attempt<$name>', [
            Closure(
              '()',
              Call(member.member, [
                Call(
                  (member.nullable
                          ? member.shape.nullableReader(file)
                          : member.shape.reader)
                      .flat,
                  const [Atom('json')],
                ),
              ]),
            ),
          ]),
        Call(unknown, const [Atom('json')]),
      ]),
    );
  });
}

/// Prints one member of an inline union, wrapping a value of [shape].
void printInlineMember(
  DartFile file, {
  required String name,
  required String union,
  required Shape shape,
  required bool nullable,
}) {
  final w = file.writer;
  final c = file.core;
  final type = shape.spelled(nullable: nullable);
  final spoken = type.replaceAll(RegExp(r'\b(core|rfc7946|typed_data)\.'), '');
  w.doc(
    '${DartText.upperFirst(DartText.article(union))} `$union` that is '
    '${DartText.article(spoken)} `$spoken`.',
  );
  w.header('final class $name', ' implements $union', () {
    w.doc('Wraps [value].');
    w.line('const $name(this.value);');
    w.line();
    w.doc('The value.');
    w.field(type, 'value');
    w.line();
    w.line('@${c('override')}');
    w.signature(
      '${c('Object')}? toJson',
      const [],
      body: writeValue(shape, const Atom('value'), file, nullable: nullable),
    );
    w.line();
    equality(file, name, [(name: 'value', deep: shape.deep)]);
  });
}
