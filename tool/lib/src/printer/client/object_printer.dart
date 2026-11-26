import '../model/printer_error.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'member.dart';
import 'shape.dart';

/// What a printed class is besides its properties.
enum ObjectStyle {
  /// A value read and written as a JSON object.
  json,

  /// An operation's query parameters, written as the request's query and never read.
  query,

  /// A `multipart/form-data` body, written as its parts and never read.
  form,
}

/// The printer of one `final class` per object: its properties, a constructor taking the
/// required ones as `required` named parameters and the optional ones as optional named
/// parameters, a setter for each three-state property, `fromJson` and `toJson` printed with
/// it, and structural equality.
final class ObjectPrinter {
  /// A printer writing into [file].
  ObjectPrinter(this.file);

  /// The file the class is printed in.
  final DartFile file;

  /// Prints the class [name].
  void print({
    required String name,
    required String doc,
    required List<Member> members,
    ObjectStyle style = ObjectStyle.json,
    List<String> interfaces = const [],
    String? deprecation,
    String? pagedQuery,
    Map<String, String> partTypes = const {},
  }) {
    final names = <String>{};
    for (final member in members) {
      if (!names.add(member.name)) {
        throw PrinterError('$name: two properties named `${member.name}`');
      }
      if (member.name == name) {
        throw PrinterError('$name: a property named like its type');
      }
    }
    final w = file.writer;
    final c = file.core;
    w.doc(doc);
    if (deprecation != null) {
      w.line('@${c('Deprecated')}(${DartText.literal(deprecation)})');
    }
    final implementsClause = interfaces.isEmpty
        ? ''
        : ' implements ${interfaces.join(', ')}';
    w.header('final class $name', implementsClause, () {
      final parameters = [
        for (final member in members)
          if (member.isParameter)
            member.presence == Presence.optional
                ? 'this.${member.name}'
                : 'required this.${member.name}',
      ];
      final constant = !members.any(
        (member) => member.presence == Presence.threeStates,
      );
      w.doc(_constructorDoc(name, members, style));
      w.signature(
        '${constant ? 'const ' : ''}$name',
        parameters,
        named: true,
        returnType: false,
      );
      for (final member in members) {
        w.line();
        _member(member);
      }
      switch (style) {
        case ObjectStyle.json:
          w.line();
          _fromJson(name, members);
          w.line();
          _toJson(
            members,
            overrides: interfaces.isNotEmpty && pagedQuery == null,
          );
        case ObjectStyle.query:
          if (pagedQuery != null) {
            w.line();
            _withPage(name, members, pagedQuery);
          }
          w.line();
          _toJson(members, overrides: false, doc: _queryDoc);
        case ObjectStyle.form:
          w.line();
          _toMultipart(name, members, partTypes);
      }
      w.line();
      equality(file, name, [
        for (final member in members)
          if (member.presence != Presence.constant)
            (
              name: member.presence == Presence.threeStates
                  ? member.storage
                  : member.name,
              deep:
                  member.presence != Presence.threeStates && member.shape.deep,
            ),
      ]);
    });
  }

  static const String _queryDoc =
      'The query as the request carries it: one entry to a parameter, and none '
      'for a parameter left `null`.';

  String _constructorDoc(String name, List<Member> members, ObjectStyle style) {
    final threeStates = members.where(
      (member) => member.presence == Presence.threeStates,
    );
    final what = switch (style) {
      ObjectStyle.json =>
        'Creates ${DartText.article(name)} `$name` from the properties it is given.',
      ObjectStyle.query => 'Creates the query from the parameters it is given.',
      ObjectStyle.form => 'Creates the form from the parts it is given.',
    };
    if (threeStates.isEmpty) return what;
    return '$what\n\n${DartText.listed([for (final m in threeStates) m.name])} '
        '${threeStates.length == 1 ? 'is a setter' : 'are setters'}, '
        'assigned in a cascade after the type is built.';
  }

  void _member(Member member) {
    final w = file.writer;
    w.doc(member.doc);
    if (member.deprecation case final message?) {
      w.line('@${file.core('Deprecated')}(${DartText.literal(message)})');
    }
    if (member.overrides) w.line('@${file.core('override')}');
    switch (member.presence) {
      case Presence.constant:
        w.signature(
          '${member.type} get ${member.name}',
          null,
          body: Atom(member.constant ?? ''),
        );
      case Presence.threeStates:
        final assigned = '${file.wire('Assigned')}<${member.type}>';
        w.signature(
          '${member.type} get ${member.name}',
          null,
          body: Atom('${member.storage}?.value'),
        );
        w.line();
        w.doc('Assigns `${member.name}`, `null` included, which is then sent.');
        w.signature('set ${member.name}', [
          '${member.type} value',
        ], body: Atom('${member.storage} = $assigned(value)'));
        w.line();
        w.line('$assigned? ${member.storage};');
      case Presence.required || Presence.requiredNullable || Presence.optional:
        w.field(member.type, member.name);
    }
  }

  /// The expression reading [member] from `map`.
  Code read(Member member) {
    final key = DartText.literal(member.name);
    if (member.shape.admitsNull) return Atom('map[$key]');
    final presentOnly = member.presence == Presence.required;
    return Call(file.wire(presentOnly ? 'field' : 'fieldOrNull'), [
      const Atom('map'),
      Atom(key),
      member.shape.reader,
    ]);
  }

  void _fromJson(String name, List<Member> members) {
    final w = file.writer;
    final c = file.core;
    final parameters = members.where((member) => member.isParameter).toList();
    final threeStates = members
        .where((member) => member.presence == Presence.threeStates)
        .toList();
    w.doc(
      'Reads ${DartText.article(name)} `$name` from the JSON object the contract describes, '
      'ignoring '
      'every key it does not declare.',
    );
    w.method('static $name fromJson', ['${c('Object')}? json'], () {
      final object = file.wire('object');
      if (parameters.isEmpty && threeStates.isEmpty) {
        w.line('$object(json);');
        w.line('return const $name();');
        return;
      }
      w.line('final map = $object(json);');
      final built = Call(name, [
        for (final member in parameters) Named(member.name, read(member)),
      ]);
      if (threeStates.isEmpty) {
        w.statement(built, lead: 'return ');
        return;
      }
      w.statement(built, lead: 'final result = ');
      for (final member in threeStates) {
        w.block('if (map.containsKey(${DartText.literal(member.name)})) {', () {
          w.statement(read(member), lead: 'result.${member.name} = ');
        });
      }
      w.line('return result;');
    });
  }

  /// The map entry writing [member], or `null` where it writes none.
  Code entry(Member member) {
    final key = DartText.literal(member.name);
    switch (member.presence) {
      case Presence.required:
        return Named(
          key,
          writeValue(member.shape, Atom(member.name), file, nullable: false),
        );
      case Presence.requiredNullable:
        return Named(
          key,
          writeValue(member.shape, Atom(member.name), file, nullable: true),
        );
      case Presence.optional:
        return Named(
          key,
          Lead(
            '?',
            writeValue(member.shape, Atom(member.name), file, nullable: true),
          ),
        );
      case Presence.threeStates:
        return Lead(
          'if (${member.storage} case final assigned?) ',
          Named(
            key,
            writeValue(
              member.shape,
              const Atom('assigned.value'),
              file,
              nullable: true,
            ),
          ),
        );
      case Presence.constant:
        return Named(key, Atom(member.name));
    }
  }

  void _toJson(List<Member> members, {required bool overrides, String? doc}) {
    final w = file.writer;
    final c = file.core;
    w.doc(doc ?? 'The JSON object the contract describes.');
    if (overrides) w.line('@${c('override')}');
    w.signature(
      '${c('Map')}<${c('String')}, ${c('Object')}?> toJson',
      const [],
      body: Collection.braces([for (final member in members) entry(member)]),
    );
  }

  void _withPage(String name, List<Member> members, String pagedQuery) {
    final w = file.writer;
    final c = file.core;
    w.doc(
      'This query with its `cursor` and `limit` replaced, every other parameter '
      'as it is, which is how a walk asks for each page.',
    );
    w.line('@${c('override')}');
    w.signature(
      '$name withPage',
      ['required ${c('String')}? cursor', 'required ${c('int')} limit'],
      named: true,
      body: Call(name, [
        for (final member in members)
          if (member.isParameter) Named(member.name, Atom(member.name)),
      ]),
    );
  }

  /// Prints `toMultipart`, each file part of [members] carrying the media type [partTypes] gives
  /// its property, which the model's `encoding` states, and the writer's default where it gives
  /// none.
  ///
  /// It refuses a media type for a property the form does not hold, or for a text part, which a
  /// form writes with no media type of its own.
  void _toMultipart(
    String name,
    List<Member> members,
    Map<String, String> partTypes,
  ) {
    for (final property in partTypes.keys) {
      final member = members.where((member) => member.name == property);
      if (member.isEmpty) {
        throw PrinterError(
          '$name: an encoding for `$property`, which the form does not hold',
        );
      }
      if (!member.single.shape.binary) {
        throw PrinterError(
          '$name: an encoding for `$property`, a text part, which is sent with no media type of '
          'its own',
        );
      }
    }
    final w = file.writer;
    final fields = <Code>[];
    final files = <Code>[];
    for (final member in members) {
      final key = DartText.literal(member.name);
      if (member.presence == Presence.threeStates ||
          member.presence == Presence.constant) {
        throw PrinterError(
          '`${member.name}`: a form part that is no plain property',
        );
      }
      final present = member.presence == Presence.required;
      if (member.shape.binary) {
        final part = file.prefixed(Prefixed.transport, 'MultipartFile');
        final type = partTypes[member.name];
        List<Code> arguments(String value) => [
          Named('bytes', Atom(value)),
          if (type != null) Named('contentType', Atom(DartText.literal(type))),
        ];
        files.add(
          present
              ? Named(key, Call(part, arguments(member.name)))
              : Lead(
                  'if (${member.name} case final value?) ',
                  Named(key, Call(part, arguments('value'))),
                ),
        );
        continue;
      }
      final text = member.shape.text;
      if (text == null) {
        throw PrinterError('`${member.name}`: a form part with no text');
      }
      if (present) {
        fields.add(Named(key, Atom(text(member.name))));
      } else if (text('value') == 'value') {
        fields.add(Named(key, Atom('?${member.name}')));
      } else {
        fields.add(
          Lead(
            'if (${member.name} case final value?) ',
            Named(key, Atom(text('value'))),
          ),
        );
      }
    }
    final body = file.prefixed(Prefixed.transport, 'MultipartBody');
    w.doc(
      'The form as the request carries it: one part to a property, in the '
      "contract's order, and none for a property left `null`.",
    );
    w.signature(
      '$body toMultipart',
      const [],
      body: Call(body, [
        if (fields.isNotEmpty) Named('fields', Collection.braces(fields)),
        if (files.isNotEmpty) Named('files', Collection.braces(files)),
      ]),
    );
  }
}

/// Prints `==` and `hashCode` over [fields], each compared by its contents where it is `deep`,
/// after an identity check, so a value compared with itself, as a redraw compares an unchanged
/// one, reads none of them.
void equality(
  DartFile file,
  String type,
  List<({String name, bool deep})> fields,
) {
  final w = file.writer;
  final c = file.core;
  w.line('@${c('override')}');
  String mine(String field) => field == 'other' ? 'this.other' : field;
  w.signature(
    '${c('bool')} operator ==',
    ['${c('Object')} other'],
    body: identityFirst(c('identical'), [
      Atom('other is $type'),
      for (final field in fields)
        field.deep
            ? Call(file.wire('same'), [
                Atom('other.${field.name}'),
                Atom(mine(field.name)),
              ])
            : Atom('other.${field.name} == ${mine(field.name)}'),
    ]),
  );
  w.line();
  w.line('@${c('override')}');
  if (fields.isEmpty) {
    w.line('${c('int')} get hashCode => ${DartText.literal(type)}.hashCode;');
    return;
  }
  w.signature(
    '${c('int')} get hashCode',
    null,
    body: Call(c('Object.hashAll'), [
      Collection.list([
        for (final field in fields)
          field.deep
              ? Call(file.wire('hashOf'), [Atom(field.name)])
              : Atom(field.name),
      ]),
    ]),
  );
}
