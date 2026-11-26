import '../model/model.dart';
import '../model/printer_error.dart';
import '../model/property.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'member.dart';
import 'object_printer.dart';
import 'printed_files.dart';
import 'shape.dart';
import 'space.dart';
import 'surface_printer.dart';

/// The printer of the webhook event each public type of the REST surface's `webhooks` is
/// delivered as: an abstract `WebhookEvent`, never `sealed`, one class extending it to a type,
/// carrying the envelope's members, the object the type carries at `data.object` and, at
/// `data.previous_attributes`, the former value of each field its change moved, and an
/// `UnknownWebhookEvent` holding the envelope of an event this build cannot type (SPEC.md
/// section 3).
///
/// Every fact is checked against the model before a line is printed: an envelope other than
/// `WebhookEvent`, an envelope whose `type` or `data` is not the shape every entry narrows, an
/// object that names no object component of the union `data.object` is, a previous attribute that
/// is no field of its object, a type listed twice or folded to a name another type takes, and a
/// set of types that differs from the members of the enum the envelope's `type` names, are each
/// refused by name.
final class WebhookPrinter {
  /// A printer of [surface]'s webhooks into [files].
  WebhookPrinter(this.surface, this.files);

  /// The REST surface's printer.
  final SurfacePrinter surface;

  /// Where the files go.
  final PrintedFiles files;

  /// The envelope every event is delivered in.
  static const String envelopeName = 'WebhookEvent';

  /// The names the printed family takes besides one per type.
  static const String unknownName = 'UnknownWebhookEvent';

  /// The generic `data` every typed event carries.
  static const String dataName = 'WebhookEventPayloadData';

  /// The names a typed event declares of its own, which no envelope member may take.
  static const Set<String> ownMembers = {
    'envelope',
    'data',
    'fromJson',
    'fromEnvelope',
    'toJson',
    'moved',
  };

  /// Every class printed, with its path, in the order printed.
  final Map<String, String> printed = {};

  /// The class each event type is read as, by the type, in the model's order.
  final Map<String, String> eventTypes = {};

  Space get _space => surface.space;

  /// The unit every event is received in, which the model states on each: the admin unit's.
  Unit unit = Unit.admin;

  String _path(String name) =>
      unit.at('lib/src/generated/webhooks/${DartText.snakeCase(name)}.dart');

  /// Prints every event of [webhooks] into the unit they are received in, or nothing where the
  /// surface delivers none, refusing events of two units.
  void printAll(List<Webhook> webhooks) {
    if (webhooks.isEmpty) return;
    unit = webhooks.first.unit;
    for (final webhook in webhooks) {
      if (webhook.unit != unit) {
        throw PrinterError(
          '${webhook.site}: received in the ${webhook.unit.name} unit, where '
          '`${webhooks.first.type}` is received in the ${unit.name} unit: every event is received '
          'in one',
        );
      }
    }
    final envelope = _space.schemas[envelopeName];
    if (envelope is! ObjectSchema || envelope.isEnvelope) {
      throw PrinterError(
        'rest.$envelopeName: the webhook envelope names no object component',
      );
    }
    final properties = envelope.properties;
    final type = properties
        .where((property) => property.name == 'type')
        .firstOrNull;
    if (type == null || !type.required || type.type.nullable) {
      throw PrinterError(
        'rest.$envelopeName: an envelope with no required `type`, which names the event',
      );
    }
    final enumeration = switch (type.type) {
      RefNode(:final name) => switch (_space.schemas[name]) {
        final EnumSchema schema when schema.valueType == 'string' => schema,
        _ => throw PrinterError(
          'rest.$envelopeName.type: neither a string nor an enum of strings',
        ),
      },
      ScalarNode(kind: ScalarKind.string, inlineEnum: null) => null,
      _ => throw PrinterError(
        'rest.$envelopeName.type: neither a string nor an enum of strings',
      ),
    };
    final data = _dataComponent(properties);
    for (final property in properties) {
      if (ownMembers.contains(property.name) && property.name != 'data') {
        throw PrinterError(
          'rest.$envelopeName.${property.name}: a member a typed event declares of its own',
        );
      }
    }
    final entries = _checked(webhooks, data);
    if (enumeration != null) {
      _checkTypes(
        entries.map((entry) => entry.webhook.type).toSet(),
        enumeration,
      );
    }

    _printBase(envelope, data, entries);
    _printUnknown();
    _printData(data);
    for (final entry in entries) {
      _printEvent(entry, data);
      if (entry.fields.isNotEmpty) _printPreviousAttributes(entry);
    }
  }

  ({String name, Property object, Property previous, String? union})
  _dataComponent(List<Property> properties) {
    const site = 'rest.$envelopeName.data';
    final data = properties
        .where((property) => property.name == 'data')
        .firstOrNull;
    final reference = data?.type;
    if (data == null ||
        !data.required ||
        reference is! RefNode ||
        reference.nullable) {
      throw PrinterError(
        '$site: an envelope whose required `data` names no object component',
      );
    }
    final schema = _space.schemas[reference.name];
    if (schema is! ObjectSchema) {
      throw PrinterError(
        '$site: an envelope whose required `data` names no object component',
      );
    }
    final object = schema.properties
        .where((property) => property.name == 'object')
        .firstOrNull;
    final previous = schema.properties
        .where((property) => property.name == 'previous_attributes')
        .firstOrNull;
    if (schema.properties.length != 2 ||
        object == null ||
        !object.required ||
        previous == null ||
        previous.required) {
      throw PrinterError(
        '$site: `${schema.name}` is not a required `object` and an optional `previous_attributes`, '
        'which are what an entry narrows',
      );
    }
    String? union;
    switch (object.type) {
      case RefNode(:final name, nullable: false)
          when _space.schemas[name] is UnionSchema:
        union = name;
      case AnyNode():
        union = null;
      default:
        throw PrinterError('$site.object: neither a union nor any value');
    }
    if (previous.type case MapNode(keys: null, values: AnyNode())) {
      return (
        name: schema.name,
        object: object,
        previous: previous,
        union: union,
      );
    }
    throw PrinterError('$site.previous_attributes: no map of any value');
  }

  List<_Entry> _checked(
    List<Webhook> webhooks,
    ({String name, Property object, Property previous, String? union}) data,
  ) {
    final entries = <_Entry>[];
    final types = <String>{};
    final names = <String, String>{};
    final members = switch (data.union) {
      final union? => {
        for (final member in (_space.schemas[union] as UnionSchema).members)
          member.type,
      },
      null => null,
    };
    for (final webhook in webhooks) {
      final site = webhook.site;
      if (webhook.envelope != envelopeName) {
        throw PrinterError(
          '$site: delivered in `${webhook.envelope}`, and this printer prints `$envelopeName` alone',
        );
      }
      final object = _space.schemas[webhook.object];
      if (object is! ObjectSchema || object.isEnvelope) {
        throw PrinterError(
          '$site: `${webhook.object}` names no object component',
        );
      }
      if (members != null && !members.contains(webhook.object)) {
        throw PrinterError(
          '$site: `${webhook.object}` is no member of `${data.union}`',
        );
      }
      final fields = <Property>[];
      for (final field in webhook.previousAttributes) {
        final property = object.properties
            .where((property) => property.name == field)
            .firstOrNull;
        if (property == null) {
          throw PrinterError(
            '$site: the previous attribute `$field` is no field of `${webhook.object}`',
          );
        }
        if (fields.any((other) => other.name == field)) {
          throw PrinterError('$site: `$field` named twice');
        }
        if (field == 'moved') {
          throw PrinterError(
            '$site: a previous attribute named `moved`, which the type uses',
          );
        }
        fields.add(property);
      }
      if (!types.add(webhook.type)) {
        throw PrinterError('$site: a type listed twice');
      }
      final folded = DartText.upperCamel(webhook.type);
      final name = '${folded}Event';
      final previous = fields.isEmpty ? null : '${folded}PreviousAttributes';
      for (final taken in [name, ?previous]) {
        if (!DartText.isTypeName(taken) ||
            const {envelopeName, unknownName, dataName}.contains(taken) ||
            names.containsKey(taken)) {
          throw PrinterError(
            '$site: read as `$taken`, a name ${names[taken] ?? 'the printer'} takes',
          );
        }
        names[taken] = webhook.type;
      }
      entries.add(
        _Entry(
          webhook: webhook,
          name: name,
          previous: previous,
          fields: fields,
        ),
      );
    }
    return entries;
  }

  void _checkTypes(Set<String> types, EnumSchema enumeration) {
    final declared = {
      for (final member in enumeration.members) '${member.value}',
    };
    final unlisted = declared.difference(types).toList()..sort();
    final undeclared = types.difference(declared).toList()..sort();
    if (unlisted.isEmpty && undeclared.isEmpty) return;
    throw PrinterError(
      'rest.webhooks and `${enumeration.name}` disagree: '
      '${unlisted.isEmpty ? '' : 'no webhook for ${unlisted.join(', ')}; '}'
      '${undeclared.isEmpty ? '' : 'no member for ${undeclared.join(', ')}; '}'
      'each type is one webhook and one member',
    );
  }

  void _printBase(
    ObjectSchema envelope,
    ({String name, Property object, Property previous, String? union}) data,
    List<_Entry> entries,
  ) {
    final file = files.open(_path(envelopeName));
    final w = file.writer;
    final c = file.core;
    final shapes = SurfaceShapes(_space, file);
    final contract = shapes.refer(envelopeName);
    final unknown = _refer(file, unknownName);
    w.doc(
      'A webhook event as Mountaya delivers it to an endpoint, typed by its `type`: one '
      'class extending it to each public type the contract\'s `webhooks` lists, carrying '
      'every member of the envelope, the object the type carries at `data.object` and, at '
      '`data.previous_attributes`, the former value of each field its change moved.\n\n'
      'An event this build cannot type is ${DartText.article(unknownName)} `$unknownName`, '
      'holding the contract\'s '
      'envelope: one of a type it does not know, which a later contract adds, or one whose '
      'payload its types do not read. It is delivered rather than refused, so a receiver '
      'still acknowledges it and deduplicates it by its `id`. The family is not `sealed`, so '
      'a type the contract adds breaks no receiver\'s `switch`.',
    );
    w.block('abstract class $envelopeName {', () {
      w.doc('An event of [envelope].');
      w.line('const $envelopeName({required this.envelope});');
      w.line();
      w.doc(
        'The event as the contract\'s envelope reads it, every member of which the getters read.',
      );
      w.line('final $contract envelope;');
      for (final property in envelope.properties) {
        if (property.name == 'data') continue;
        final member = surface.member(
          property,
          shapes,
          usage: const ['response'],
          threeStates: false,
        );
        w.line();
        w.doc(member.doc);
        w.signature(
          '${member.type} get ${member.name}',
          null,
          body: Atom('envelope.${member.name}'),
        );
      }
      w.line();
      w.doc(
        'Reads the event a delivery\'s body holds, typed by its `type`, or '
        '${DartText.article(unknownName)} `$unknownName` '
        'where this build cannot type it.\n\n'
        'It throws a `FormatException` where the body holds no envelope at all.',
      );
      w.method('static $envelopeName fromJson', ['${c('Object')}? json'], () {
        w.line('final envelope = _envelope(json);');
        w.line('final ${c('String')} type = envelope.type;');
        w.block('try {', () {
          w.line('final typed = switch (type) {');
          w.nested(() {
            for (final entry in entries) {
              w.arm(
                DartText.literal(entry.webhook.type),
                Call('${_refer(file, entry.name)}.fromEnvelope', const [
                  Atom('envelope'),
                ]),
              );
            }
            w.line('_ => null,');
          });
          w.line('};');
          w.line('if (typed != null) return typed;');
        }, closing: '} on ${c('FormatException')} {');
        w.nested(() {
          w.line(
            '// A payload this build\'s types do not read is delivered as unknown.',
          );
        });
        w.line('}');
        w.line('return $unknown(envelope: envelope);');
      });
      w.line();
      _printEnvelopeReading(file, shapes, envelope, data);
      w.line();
      w.doc('The event as it was delivered, the envelope\'s JSON object.');
      w.line(
        '${c('Map')}<${c('String')}, ${c('Object')}?> toJson() => envelope.toJson();',
      );
      w.line();
      w.line('@${c('override')}');
      w.signature(
        '${c('bool')} operator ==',
        ['${c('Object')} other'],
        body: identityFirst(c('identical'), const [
          Atom('other is $envelopeName'),
          Atom('other.runtimeType == runtimeType'),
          Atom('other.envelope == envelope'),
        ]),
      );
      w.line();
      w.line('@${c('override')}');
      w.line(
        '${c('int')} get hashCode => ${c('Object')}.hash(runtimeType, envelope);',
      );
    });
    files.emit(file);
    printed[envelopeName] = file.path;
  }

  /// Prints `_envelope`, which reads the contract's envelope, or, where its types do not read its
  /// object, the envelope with its object held as it arrived.
  void _printEnvelopeReading(
    DartFile file,
    SurfaceShapes shapes,
    ObjectSchema envelope,
    ({String name, Property object, Property previous, String? union}) data,
  ) {
    final w = file.writer;
    final c = file.core;
    final contract = shapes.refer(envelopeName);
    final reader = ObjectPrinter(file);
    w.method('static $contract _envelope', ['${c('Object')}? json'], () {
      w.line('final map = ${file.wire('object')}(json);');
      w.block('try {', () {
        w.line('return $contract.fromJson(map);');
      }, closing: '} on ${c('FormatException')} {');
      w.nested(() {
        w.line(
          '// The object this build\'s types do not read is held as it arrived.',
        );
        w.line(
          "final data = ${file.wire('field')}(map, 'data', ${file.wire('object')});",
        );
        final arguments = <Code>[];
        for (final property in envelope.properties) {
          final member = surface.member(
            property,
            shapes,
            usage: const ['response'],
            threeStates: false,
          );
          if (!member.isParameter) continue;
          if (property.name != 'data') {
            arguments.add(Named(member.name, reader.read(member)));
            continue;
          }
          final object = data.union == null
              ? const Atom("data['object']")
              : Call(shapes.refer('Unknown${data.union}'), [
                  Call(file.wire('field'), [
                    const Atom('data'),
                    const Atom("'object'"),
                    Atom(file.wire('object')),
                  ]),
                ]);
          arguments.add(
            Named(
              'data',
              Call(shapes.refer(data.name), [
                Named('object', object),
                Named(
                  'previous_attributes',
                  Call(file.wire('fieldOrNull'), [
                    const Atom('data'),
                    const Atom("'previous_attributes'"),
                    Atom(file.wire('openMap')),
                  ]),
                ),
              ]),
            ),
          );
        }
        w.statement(Call(contract, arguments), lead: 'return ');
      });
      w.line('}');
    });
  }

  String _refer(DartFile file, String name) {
    file.import(_path(name), names: [name]);
    return name;
  }

  void _printUnknown() {
    final file = files.open(_path(unknownName));
    final w = file.writer;
    final base = _refer(file, envelopeName);
    w.doc(
      'A webhook event this build cannot type: one of a type it does not know, which a later '
      'contract adds, or one whose payload its types do not read, as the contract\'s envelope '
      'holds it.',
    );
    w.header('final class $unknownName', ' extends $base', () {
      w.doc('An event of [envelope].');
      w.line('const $unknownName({required super.envelope});');
    });
    files.emit(file);
    printed[unknownName] = file.path;
  }

  void _printData(
    ({String name, Property object, Property previous, String? union}) data,
  ) {
    final file = files.open(_path(dataName));
    final w = file.writer;
    final c = file.core;
    w.doc(
      'What a typed webhook event says about its object: the object as its type carries it, '
      '`O`, and the former value of each field its change moved, `P`, which is `Never` for a '
      'type whose change moves none.',
    );
    w.block('final class $dataName<O, P> {', () {
      w.doc(
        'The data of [object], with the [previous_attributes] its change moved.',
      );
      w.line(
        'const $dataName({required this.object, this.previous_attributes});',
      );
      w.line();
      w.doc(data.object.description ?? "The contract's `object`.");
      w.line('final O object;');
      w.line();
      w.doc(
        '${data.previous.description ?? "The contract's `previous_attributes`."}\n\n'
        'It is always `null` where `P` is `Never`, a type whose change moves no field.',
      );
      w.line('final P? previous_attributes;');
      w.line();
      w.line('@${c('override')}');
      w.signature(
        '${c('bool')} operator ==',
        ['${c('Object')} other'],
        body: identityFirst(c('identical'), const [
          Atom('other is $dataName<O, P>'),
          Atom('other.object == object'),
          Atom('other.previous_attributes == previous_attributes'),
        ]),
      );
      w.line();
      w.line('@${c('override')}');
      w.line(
        '${c('int')} get hashCode => ${c('Object')}.hash(object, previous_attributes);',
      );
    });
    files.emit(file);
    printed[dataName] = file.path;
  }

  void _printEvent(
    _Entry entry,
    ({String name, Property object, Property previous, String? union}) data,
  ) {
    final file = files.open(_path(entry.name));
    final w = file.writer;
    final c = file.core;
    final shapes = SurfaceShapes(_space, file);
    final base = _refer(file, envelopeName);
    final typed = _refer(file, dataName);
    final object = shapes.refer(entry.webhook.object);
    final previous = entry.previous == null
        ? c('Never')
        : _refer(file, entry.previous ?? '');
    final webhook = entry.webhook;
    final summary = webhook.summary == null
        ? '.'
        : ': ${DartText.oneLine(webhook.summary ?? '')}';
    w.doc(
      '`${webhook.type}`$summary'
      '${webhook.description == null ? '' : '\n\n${webhook.description}'}',
    );
    w.header('final class ${entry.name}', ' extends $base', () {
      w.doc('An event of [envelope], carrying [data].');
      w.signature(
        'const ${entry.name}',
        const ['required super.envelope', 'required this.data'],
        named: true,
        returnType: false,
      );
      w.line();
      w.doc(
        'What the event says about its object: the object, '
        '${DartText.article(webhook.object)} `${webhook.object}`'
        '${entry.previous == null ? '' : ', and the former value of each field its change moved'}.',
      );
      w.field('$typed<$object, $previous>', 'data');
      w.line();
      w.doc(
        'Reads the event from [envelope], or answers `null` where its `data.object` is no '
        '`${webhook.object}`.'
        '${entry.previous == null ? '' : ' It throws a `FormatException` where its previous attributes do not read.'}',
      );
      w.method(
        'static ${entry.name}? fromEnvelope',
        ['${shapes.refer(envelopeName)} envelope'],
        () {
          w.line('final object = envelope.data.object;');
          w.block('if (object is! $object) {', () => w.line('return null;'));
          w.statement(
            Call(entry.name, [
              const Named('envelope', Atom('envelope')),
              Named(
                'data',
                Call(typed, [
                  const Named('object', Atom('object')),
                  if (entry.previous case final previous?)
                    Named(
                      'previous_attributes',
                      Call(file.wire('orNull'), [
                        const Atom('envelope.data.previous_attributes'),
                        Atom('$previous.fromJson'),
                      ]),
                    ),
                ]),
              ),
            ]),
            lead: 'return ',
          );
        },
      );
    });
    files.emit(file);
    printed[entry.name] = file.path;
    eventTypes[entry.webhook.type] = entry.name;
  }

  void _printPreviousAttributes(_Entry entry) {
    final name = entry.previous ?? '';
    final file = files.open(_path(name));
    final w = file.writer;
    final c = file.core;
    final shapes = SurfaceShapes(_space, file);
    final webhook = entry.webhook;
    final members = [
      for (final field in entry.fields)
        Member(
          name: field.name,
          shape: shapes.of(field.type, usage: const ['response']),
          presence: Presence.optional,
          doc:
              '${field.description ?? "The contract's `${field.name}`."}\n\n'
              '${shapes.nullable(field.type) ? 'The value it held before the change: `null` where it held `null` and where the change did not move it, which [moved] tells apart.' : 'The value it held before the change, and `null` where the change did not move it.'}',
          deprecation: field.deprecated
              ? DartText.firstSentence(field.description)
              : null,
        ),
    ];
    final setOfStrings = '${c('Set')}<${c('String')}>';
    w.doc(
      'The former value of each field ${DartText.article(webhook.type)} `${webhook.type}` '
      'event\'s change moved, as its '
      '`data.previous_attributes` carries them, each typed as `${webhook.object}` types it.',
    );
    w.block('final class $name {', () {
      w.doc(
        'The attributes given, the fields the change [moved] named by name.',
      );
      w.signature(
        'const $name',
        [
          for (final member in members) 'this.${member.name}',
          'this.moved = const {}',
        ],
        named: true,
        returnType: false,
      );
      for (final member in members) {
        w.line();
        w.doc(member.doc);
        if (member.deprecation case final message?) {
          w.line('@${c('Deprecated')}(${DartText.literal(message)})');
        }
        w.field(member.type, member.name);
      }
      w.line();
      w.doc(
        'The fields the change moved, by name, each of which the attributes hold.',
      );
      w.line('final $setOfStrings moved;');
      w.line();
      w.doc(
        'Reads the attributes from `data.previous_attributes`, ignoring every field the type does not name.',
      );
      final reader = ObjectPrinter(file);
      w.method('static $name fromJson', ['${c('Object')}? json'], () {
        w.line('final map = ${file.wire('object')}(json);');
        w.statement(
          Call(name, [
            for (final member in members)
              Named(member.name, reader.read(member)),
            Named(
              'moved',
              Call(file.wire('keysOf'), [
                const Atom('map'),
                Collection.list([
                  for (final member in members)
                    Atom(DartText.literal(member.name)),
                ]),
              ]),
            ),
          ]),
          lead: 'return ',
        );
      });
      w.line();
      w.doc(
        'The attributes as `data.previous_attributes` carries them, each field moved and no other.',
      );
      w.signature(
        '${c('Map')}<${c('String')}, ${c('Object')}?> toJson',
        const [],
        body: Collection.braces([
          for (final member in members)
            Lead(
              'if (moved.contains(${DartText.literal(member.name)})) ',
              Named(
                DartText.literal(member.name),
                writeValue(
                  member.shape,
                  Atom(member.name),
                  file,
                  nullable: true,
                ),
              ),
            ),
        ]),
      );
      w.line();
      equality(file, name, [
        for (final member in members)
          (name: member.name, deep: member.shape.deep),
        (name: 'moved', deep: true),
      ]);
    });
    files.emit(file);
    printed[name] = file.path;
  }
}

final class _Entry {
  _Entry({
    required this.webhook,
    required this.name,
    required this.previous,
    required this.fields,
  });

  final Webhook webhook;
  final String name;
  final String? previous;
  final List<Property> fields;
}
