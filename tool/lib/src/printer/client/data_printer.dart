import '../model/data_surface.dart';
import '../model/printer_error.dart';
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

/// What a Data API name declares.
enum DataKind {
  /// An object type, which a result is made of.
  object,

  /// An input type, which a caller builds.
  input,

  /// An enum.
  enumeration,
}

/// The mapping of the Data API's type references onto Dart shapes, in one file.
final class DataShapes {
  /// The shapes of [data] as [file] spells them, in a type a request carries where [sent]: an
  /// input's, and no result's.
  DataShapes(this.data, this.file, {this.sent = false});

  /// The Data API's namespace.
  final DataSpace data;

  /// The file the shapes are spelled in.
  final DartFile file;

  /// Whether the shapes are a type's a request carries, an input's.
  final bool sent;

  /// [name], a Data API type, as the file spells it, its import registered.
  String refer(String name) {
    if (file.path.startsWith(Unit.core.at('lib/src/generated/data/'))) {
      file.import(data.fileOf(name), names: [name]);
      return name;
    }
    return file.prefixed(Prefixed.dataSchema, name);
  }

  /// The shape of [type], a type that is present.
  Shape of(DataType type) {
    switch (type) {
      case NamedDataType(:final name):
        if (data.scalars[name] case final scalar?) return _scalar(scalar);
        switch (data.kinds[name]) {
          case DataKind.enumeration:
            final type = refer(name);
            return Shape(
              type: type,
              reader: Atom('$type.fromJson'),
              writer: const IdentityWriter(),
              text: (value) => value,
            );
          case DataKind.object || DataKind.input:
            final type = refer(name);
            return Shape(
              type: type,
              reader: Atom('$type.fromJson'),
              writer: const MethodWriter('toJson'),
            );
          case null:
            throw PrinterError('data: `$name` names no type');
        }
      case ListDataType(:final items):
        final item = of(items);
        return Shape(
          type:
              '${file.core('List')}<${item.spelled(nullable: items.nullable)}>',
          reader: Call(file.wire('listOf'), [
            items.nullable ? item.nullableReader(file) : item.reader,
          ]),
          writer: item.writer.identity
              ? const IdentityWriter()
              : ListWriter(item, itemNullable: items.nullable),
          deep: true,
        );
    }
  }

  Shape _scalar(DataScalar scalar) {
    if (scalar.builtin) {
      return switch (scalar.name) {
        'Boolean' => _builtin('bool', 'boolean'),
        'Float' => _builtin('double', 'number'),
        'Int' => _builtin('int', 'integer'),
        'ID' || 'String' => _builtin('String', 'string'),
        final other => throw PrinterError(
          'data: the scalar `$other` maps onto no Dart type',
        ),
      };
    }
    switch (scalar.wireKind) {
      case 'string':
        return switch (scalar.wireFormat) {
          null => _builtin('String', 'string'),
          final format && ('date-time' || 'uri') => scalarShape(
            file,
            ScalarKind.string,
            format,
            sent: sent,
          ),
          final other => throw PrinterError(
            'data: the scalar `${scalar.name}` is a string as `$other`',
          ),
        };
      case 'geojson':
        final hand = SurfaceShapes.geometries[scalar.wireGeometry];
        if (hand == null) {
          throw PrinterError(
            'data: the scalar `${scalar.name}` is no GeoJSON geometry',
          );
        }
        final type = file.prefixed(Prefixed.rfc7946, hand);
        return Shape(
          type: type,
          reader: scalar.wireGeometry == 'Geometry'
              ? Atom(file.wire('geometry'))
              : Atom('${file.wire('geometryOf')}<$type>'),
          writer: const MethodWriter('toJson'),
        );
      default:
        throw PrinterError(
          'data: the scalar `${scalar.name}` travels in no form this printer knows',
        );
    }
  }

  Shape _builtin(String type, String reader) => Shape(
    type: file.core(type),
    reader: Atom(file.wire(reader)),
    writer: const IdentityWriter(),
    text: type == 'String' ? (value) => value : (value) => '$value.toString()',
  );
}

/// The Data API's namespace: every printed type's kind, and every scalar.
final class DataSpace {
  /// The namespace of [surface].
  DataSpace(this.surface) {
    final declared = [
      for (final object in surface.objects) (object.name, DataKind.object),
      for (final input in surface.inputs) (input.name, DataKind.input),
      for (final enumeration in surface.enums)
        (enumeration.name, DataKind.enumeration),
    ];
    for (final (name, kind) in declared) {
      if (kinds.containsKey(name)) {
        throw PrinterError('data: two types named `$name`');
      }
      if (!DartText.isTypeName(name)) {
        throw PrinterError('data: `$name` is no name Dart can spell');
      }
      kinds[name] = kind;
    }
    for (final scalar in surface.scalars) {
      if (scalars.containsKey(scalar.name) || kinds.containsKey(scalar.name)) {
        throw PrinterError('data: two types named `${scalar.name}`');
      }
      scalars[scalar.name] = scalar;
    }
  }

  /// The Data API.
  final DataSurface surface;

  /// Every printed type's kind, by name.
  final Map<String, DataKind> kinds = {};

  /// Every scalar, by name.
  final Map<String, DataScalar> scalars = {};

  /// The path of [name]'s file from the directory the packages sit in: the core's, which holds
  /// the Data API whole.
  String fileOf(String name) =>
      Unit.core.at('lib/src/generated/data/${DartText.snakeCase(name)}.dart');
}

/// The printer of the Data API's types into `lib/src/generated/data/`, one file to a type:
/// every field of a result type nullable, since a field the caller did not select is absent
/// from the answer (SPEC.md section 4).
final class DataPrinter {
  /// A printer of [data] into [files].
  DataPrinter(this.data, this.files);

  /// The Data API's namespace.
  final DataSpace data;

  /// Where the files go.
  final PrintedFiles files;

  /// Every type printed, with what it is: `object`, `input` or `enum`.
  final Map<String, String> printed = {};

  /// Prints every object, input and enum.
  void printAll() {
    for (final object in data.surface.objects) {
      _object(object, input: false);
    }
    for (final input in data.surface.inputs) {
      _object(input, input: true);
    }
    for (final enumeration in data.surface.enums) {
      final file = files.open(data.fileOf(enumeration.name));
      printEnum(
        file,
        name: enumeration.name,
        doc: enumeration.description ?? "The contract's `${enumeration.name}`.",
        integer: false,
        naming: MemberNaming.dataApi,
        values: [
          for (final member in enumeration.members)
            (
              name: member.name,
              value: member.name,
              doc:
                  member.description ??
                  '`${member.name}`, as the wire spells it.',
              deprecation: member.deprecated
                  ? DartText.firstSentence(member.description)
                  : null,
            ),
        ],
      );
      files.emit(file);
      printed[enumeration.name] = 'enum';
    }
  }

  void _object(DataObject object, {required bool input}) {
    final file = files.open(data.fileOf(object.name));
    final shapes = DataShapes(data, file, sent: input);
    final members = <Member>[];
    for (final field in object.fields) {
      final Presence presence;
      if (!input) {
        presence = Presence.optional;
      } else if (field.required) {
        presence = field.type.nullable
            ? Presence.requiredNullable
            : Presence.required;
      } else {
        presence = Presence.optional;
      }
      members.add(
        Member(
          name: field.name,
          shape: shapes.of(field.type),
          presence: presence,
          doc: field.description ?? "The contract's `${field.name}`.",
          deprecation: field.deprecated
              ? DartText.firstSentence(field.description)
              : null,
        ),
      );
    }
    final doc = object.description ?? "The contract's `${object.name}`.";
    ObjectPrinter(file).print(
      name: object.name,
      doc: input
          ? doc
          : '$doc\n\nEvery property may be null: a field the caller did not select is '
                'absent from the answer, and Dart cannot compute a result type from a '
                'selection.',
      members: members,
    );
    files.emit(file);
    printed[object.name] = input ? 'input' : 'object';
  }
}
