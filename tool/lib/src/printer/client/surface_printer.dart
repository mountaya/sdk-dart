import '../model/printer_error.dart';
import '../model/property.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'enum_printer.dart';
import 'member.dart';
import 'object_printer.dart';
import 'printed_files.dart';
import 'shape.dart';
import 'space.dart';
import 'union_printer.dart';

/// The printer of one OpenAPI surface's components and the types it writes inline, one file to
/// a type, named in `snake_case` after it, under the surface's directory.
final class SurfacePrinter {
  /// A printer of [space] into [files].
  SurfacePrinter(this.space, this.files);

  /// The surface.
  final Space space;

  /// Where the files go.
  final PrintedFiles files;

  /// Every type printed, in the order printed, with what it is: `object`, `enum`, `union`,
  /// `alias`, `geojson`, `unknown`, `member`, `form`, `query` or `body`.
  final Map<String, String> printed = {};

  /// Prints every component of [unit] but the envelope's, which an SDK declares by hand, and the
  /// GeoJSON geometries, which every type naming one names by the hand-written type itself.
  void printComponents(Unit unit) {
    for (final schema in space.schemas.values) {
      if (schema.unit != unit) continue;
      if (schema.isEnvelope) continue;
      if (schema case GeoJsonSchema(:final geometry)) {
        if (!SurfaceShapes.geometries.containsKey(geometry)) {
          throw PrinterError(
            '${schema.path}: `$geometry` is not a GeoJSON geometry',
          );
        }
        printed[schema.name] = 'geojson';
        continue;
      }
      final file = files.open(space.fileOf(schema.name));
      final shapes = SurfaceShapes(space, file);
      final doc = schema.description ?? "The contract's `${schema.name}`.";
      switch (schema) {
        case ObjectSchema(:final properties):
          final unions = space.unionsOf[schema.name] ?? const [];
          ObjectPrinter(file).print(
            name: schema.name,
            doc: doc,
            members: [
              for (final property in properties)
                member(
                  property,
                  shapes,
                  usage: schema.usage,
                  threeStates: schema.sentByRequest,
                ),
            ],
            interfaces: [for (final union in unions) shapes.refer(union)],
          );
        case EnumSchema(:final valueType, :final members):
          printEnum(
            file,
            name: schema.name,
            doc: doc,
            integer: valueType == 'integer',
            values: [for (final value in members) enumValue(value)],
          );
        case UnionSchema(:final discriminator, :final members):
          final unknown = 'Unknown${schema.name}';
          space.synthesize(unknown, schema.path, schema.unit);
          printUnion(
            file,
            name: schema.name,
            doc: doc,
            discriminator: discriminator,
            members: [
              for (final member in members)
                (value: member.value, type: shapes.refer(member.type)),
            ],
            unknown: shapes.refer(unknown),
          );
          final unknownFile = files.open(space.fileOf(unknown));
          printUnknown(
            unknownFile,
            name: unknown,
            union: SurfaceShapes(space, unknownFile).refer(schema.name),
            object: true,
          );
          files.emit(unknownFile);
          printed[unknown] = 'unknown';
        case AliasSchema(:final type):
          final shape = shapes.of(type, usage: schema.usage);
          file.writer.doc(doc);
          file.writer.assignment(
            'typedef ${schema.name}',
            Atom(shape.spelled(nullable: shapes.nullable(type))),
          );
        case GeoJsonSchema():
          throw StateError('a GeoJSON geometry is printed as no type');
      }
      files.emit(file);
      printed[schema.name] = switch (schema) {
        ObjectSchema() => 'object',
        EnumSchema() => 'enum',
        UnionSchema() => 'union',
        AliasSchema() => 'alias',
        GeoJsonSchema() => 'geojson',
      };
    }
  }

  /// Prints every inline type registered so far, and those printing them registers.
  void printInline() {
    while (true) {
      final next = space.inline.values.where((type) => !type.printed).toList();
      if (next.isEmpty) return;
      for (final type in next) {
        type.printed = true;
        final file = files.open(space.fileOf(type.name));
        final shapes = SurfaceShapes(space, file);
        switch (type) {
          case InlineObjectType(:final object, :final isForm, :final partTypes):
            ObjectPrinter(file).print(
              name: object.name,
              doc: isForm
                  ? 'The `multipart/form-data` body the contract writes inline, one part '
                        'to a property.'
                  : 'An object the contract writes inline, which it names `${object.name}`.',
              members: [
                for (final property in object.properties)
                  member(
                    property,
                    shapes,
                    usage: type.usage,
                    threeStates: !isForm && type.usage.contains('request'),
                    form: isForm,
                  ),
              ],
              style: isForm ? ObjectStyle.form : ObjectStyle.json,
              partTypes: partTypes,
            );
          case InlineEnumType(:final values):
            printEnum(
              file,
              name: values.name,
              doc:
                  'A set of values the contract writes inline, which it names `${values.name}`.',
              integer: values.valueType == 'integer',
              values: [
                for (final (index, value) in values.values.indexed)
                  (
                    name: values.names?[index],
                    value: value,
                    doc: '`$value`, as the wire spells it.',
                    deprecation: null,
                  ),
              ],
            );
          case InlineUnionType(:final union, :final unit):
            _inlineUnion(union, file, shapes, type.usage, unit);
        }
        files.emit(file);
        printed[type.name] = switch (type) {
          InlineObjectType(:final isForm) => isForm ? 'form' : 'object',
          InlineEnumType() => 'enum',
          InlineUnionType() => 'inlineUnion',
        };
      }
    }
  }

  void _inlineUnion(
    InlineUnionNode union,
    DartFile file,
    SurfaceShapes shapes,
    List<String> usage,
    Unit unit,
  ) {
    final unknown = 'Unknown${union.name}';
    space.synthesize(unknown, union.path, unit);
    final members = <({String member, Shape shape, bool nullable})>[];
    final names = <String>[];
    final labels = <String>{};
    for (final node in union.members) {
      final label = switch (node) {
        ScalarNode(kind: ScalarKind.string, format: 'date-time') => 'DateTime',
        ScalarNode(kind: ScalarKind.string, format: 'uri') => 'Url',
        ScalarNode(:final kind, :final inlineEnum) =>
          inlineEnum?.name ?? DartText.upperFirst(kind.name),
        ArrayNode() => 'List',
        MapNode() => 'Map',
        InlineObjectNode(:final object) => object.name,
        InlineUnionNode(:final name) => name,
        RefNode(:final name) => name,
        NullNode() => 'Null',
        AnyNode() => 'Value',
      };
      if (!labels.add(label)) {
        throw PrinterError('${union.path}: two members read as `$label`');
      }
      final name = '${union.name}$label';
      space.synthesize(name, union.path, unit);
      names.add(name);
      members.add((
        member: shapes.refer(name),
        shape: shapes.of(node, usage: usage),
        nullable: shapes.nullable(node),
      ));
    }
    printInlineUnion(
      file,
      name: union.name,
      doc:
          'A value the contract writes inline as one of several types, with nothing '
          'naming which, which it names `${union.name}`.',
      members: members,
      unknown: shapes.refer(unknown),
    );
    for (var i = 0; i < names.length; i++) {
      final memberFile = files.open(space.fileOf(names[i]));
      final memberShapes = SurfaceShapes(space, memberFile);
      printInlineMember(
        memberFile,
        name: names[i],
        union: memberShapes.refer(union.name),
        shape: memberShapes.of(union.members[i], usage: usage),
        nullable: memberShapes.nullable(union.members[i]),
      );
      files.emit(memberFile);
      printed[names[i]] = 'member';
    }
    final unknownFile = files.open(space.fileOf(unknown));
    printUnknown(
      unknownFile,
      name: unknown,
      union: SurfaceShapes(space, unknownFile).refer(union.name),
      object: false,
    );
    files.emit(unknownFile);
    printed[unknown] = 'unknown';
  }

  /// The printed property [property] is, in a type of [usage]; three-state where
  /// [threeStates] allows it.
  Member member(
    Property property,
    SurfaceShapes shapes, {
    required List<String> usage,
    required bool threeStates,
    bool form = false,
  }) {
    final shape = shapes.of(property.type, usage: usage);
    if (shape.binary && !form) {
      throw PrinterError(
        '`${property.name}`: bytes in a JSON object, which the wire cannot carry',
      );
    }
    final nullable = shapes.nullable(property.type);
    final type = property.type;
    final fixed =
        property.discriminatorValue ??
        (type is ScalarNode ? type.constValue : null);
    final doc = StringBuffer(
      property.description ?? "The contract's `${property.name}`.",
    );
    Presence presence;
    String? constant;
    if (fixed != null) {
      presence = Presence.constant;
      constant = constantOf(fixed, shape, members: _enumMembers(type));
      doc.write(
        property.discriminatorValue != null
            ? '\n\nIt is always `$fixed`, the value naming this member of its union, '
                  'which the type writes itself.'
            : '\n\nIt is always `$fixed`, which the type writes itself.',
      );
    } else if (property.required) {
      presence = nullable ? Presence.requiredNullable : Presence.required;
    } else {
      presence = nullable && threeStates
          ? Presence.threeStates
          : Presence.optional;
    }
    if (property.readOnly) {
      doc.write('\n\nThe server writes it, and a request never sends it.');
    }
    if (property.writeOnly) {
      doc.write('\n\nA request sends it, and the server never answers it.');
    }
    if (property.hasDefault && !property.required) {
      doc.write(
        '\n\nLeft out, the server applies the default the contract states.',
      );
    }
    if (presence == Presence.threeStates) doc.write('\n\n$threeStatesDoc');
    return Member(
      name: property.name,
      shape: shape,
      presence: presence,
      doc: doc.toString(),
      constant: constant,
      deprecation: property.deprecated
          ? DartText.firstSentence(property.description)
          : null,
    );
  }

  /// The printed name of each member of the enum [type] names, by its wire value.
  Map<Object?, String> _enumMembers(TypeNode type) {
    if (type is RefNode) {
      if (space.schemas[type.name] case EnumSchema(
        :final name,
        :final valueType,
        :final members,
      )) {
        final printed = memberNames(
          name,
          [for (final member in members) member.name],
          MemberNaming.varnames,
          integer: valueType == 'integer',
        );
        return {
          for (final (index, member) in members.indexed)
            member.value: printed[index],
        };
      }
    }
    return const {};
  }

  /// The printed value of an enum component's [member], named as `x-enum-varnames` names it.
  static EnumValue enumValue(EnumMember member) {
    final doc = StringBuffer(
      member.description ?? '`${member.value}`, as the wire spells it.',
    );
    if (member.includes.isNotEmpty) {
      final reach = member.includes.length == 1
          ? 'that scope reaches'
          : 'those scopes reach';
      doc.write(
        '\n\nIt includes ${DartText.listed(member.includes)}: a key carrying it reaches what $reach.',
      );
    }
    if (member.needs.isNotEmpty) {
      doc.write(
        '\n\nA key carrying it carries ${DartText.listed(member.needs)} beside it.',
      );
    }
    return (
      name: member.name,
      value: member.value,
      doc: doc.toString(),
      deprecation: member.deprecated
          ? DartText.firstSentence(member.description)
          : null,
    );
  }
}
