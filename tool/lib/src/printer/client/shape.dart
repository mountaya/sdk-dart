import '../model/printer_error.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'printed_files.dart';
import 'space.dart';

/// How a value of one type is spelled, read and written in one printed file.
final class Shape {
  /// The spelling of a value of [type], read by [reader] and written by [writer].
  const Shape({
    required this.type,
    required this.reader,
    required this.writer,
    this.admitsNull = false,
    this.deep = false,
    this.text,
    this.binary = false,
  });

  /// The Dart type of a value that is present, `Itinerary`, `core.List<core.String>`.
  final String type;

  /// An expression of type `T Function(core.Object?)` reading the wire JSON of a present value,
  /// which throws a `FormatException` where the value does not read.
  final Code reader;

  /// How a value is written as its wire JSON.
  final Writer writer;

  /// Whether [type] admits null on its own, as the open JSON value `core.Object?` does.
  final bool admitsNull;

  /// Whether values compare by their contents: a list or a map.
  final bool deep;

  /// How a present value is written as text, in a path or a form part, or `null` where it has
  /// no text.
  final String Function(String value)? text;

  /// Whether it is bytes, which only a `multipart/form-data` body carries.
  final bool binary;

  /// [type], nullable where [nullable] says so.
  String spelled({required bool nullable}) =>
      nullable && !admitsNull ? '$type?' : type;

  /// The reader of a value that may be null.
  Code nullableReader(DartFile file) =>
      admitsNull ? reader : Call(file.wire('nullableOf'), [reader]);
}

/// How a value is written as its wire JSON.
sealed class Writer {
  const Writer();

  /// Whether a value is its own wire JSON.
  bool get identity => this is IdentityWriter;
}

/// A value that is its own wire JSON: a string, a number, a boolean, an open vocabulary.
final class IdentityWriter extends Writer {
  /// The writer that hands a value on as its own wire JSON.
  const IdentityWriter();
}

/// A value written by one of its own methods, `toJson` or `toString`.
final class MethodWriter extends Writer {
  /// The writer calling [method].
  const MethodWriter(this.method);

  /// The method's name.
  final String method;
}

/// A value written by a function, `wire.writeDateTime`.
final class FunctionWriter extends Writer {
  /// The writer calling [function].
  const FunctionWriter(this.function);

  /// The function, as the file spells it.
  final String function;
}

/// A list whose items are written one by one.
final class ListWriter extends Writer {
  /// The writer of a list of [item].
  const ListWriter(this.item, {required this.itemNullable});

  /// The items' shape.
  final Shape item;

  /// Whether an item may be null.
  final bool itemNullable;
}

/// A map whose values are written one by one.
final class MapWriter extends Writer {
  /// The writer of a map of [value].
  const MapWriter(this.value, {required this.valueNullable});

  /// The values' shape.
  final Shape value;

  /// Whether a value may be null.
  final bool valueNullable;
}

/// [value] written as wire JSON by [shape], `null` passing through where [nullable].
///
/// [depth] numbers the variables a nested list or map writes with, so no two clash.
Code writeValue(
  Shape shape,
  Code value,
  DartFile file, {
  required bool nullable,
  int depth = 0,
}) {
  switch (shape.writer) {
    case IdentityWriter():
      return value;
    case MethodWriter(:final method):
      final call = '${nullable ? '?' : ''}.$method()';
      return value is Atom ? Atom('${value.flat}$call') : Suffixed(value, call);
    case FunctionWriter(:final function):
      return nullable
          ? Call(file.wire('orNull'), [value, Atom(function)])
          : Call(function, [value]);
    case ListWriter(:final item, :final itemNullable):
      final element = 'e$depth';
      Code body(Code list) => Collection.list([
        Lead(
          'for (final $element in ${list.flat}) ',
          writeValue(
            item,
            Atom(element),
            file,
            nullable: itemNullable,
            depth: depth + 1,
          ),
        ),
      ]);
      if (!nullable) return body(value);
      return Call(file.wire('orNull'), [
        value,
        Closure('(v$depth)', body(Atom('v$depth'))),
      ]);
    case MapWriter(value: final valueShape, :final valueNullable):
      final key = 'k$depth';
      final element = 'e$depth';
      Code body(Code map) => Collection.braces([
        Lead(
          'for (final core.MapEntry(key: $key, value: $element) in ${map.flat}.entries) ',
          Named(
            key,
            writeValue(
              valueShape,
              Atom(element),
              file,
              nullable: valueNullable,
              depth: depth + 1,
            ),
          ),
        ),
      ]);
      file.core('MapEntry');
      if (!nullable) return body(value);
      return Call(file.wire('orNull'), [
        value,
        Closure('(v$depth)', body(Atom('v$depth'))),
      ]);
  }
}

/// The mapping of the type nodes of one OpenAPI surface onto Dart shapes, in one file,
/// registering each inline type it meets.
final class SurfaceShapes {
  /// The shapes of [space] as [file] spells them.
  SurfaceShapes(this.space, this.file);

  /// The OpenAPI surface whose type nodes the shapes are mapped from.
  final Space space;

  /// The file the shapes are spelled in.
  final DartFile file;

  /// Whether [name], a type of the surface, is reached unprefixed: from a file of the surface's
  /// own directory, in either unit's package.
  bool get _inside => file.path.startsWith(
    file.unit.at('lib/src/generated/${space.directory}/'),
  );

  /// [name], a type of the surface, as the file spells it, its import registered.
  ///
  /// A file of the core naming a type of the admin unit is refused: the core is printed so that it
  /// compiles without the unit (SPEC.md section 3), and a type it names that the unit holds is a
  /// defect in the contract's `CORE_SCHEMAS`.
  String refer(String name) {
    if (file.unit == Unit.core && space.unitOf(name) == Unit.admin) {
      throw PrinterError(
        '${file.path}: the core names `$name`, a type of the admin unit, which the core '
        'compiles without',
      );
    }
    if (_inside) {
      file.import(space.fileOf(name), names: [name]);
      return name;
    }
    return file.prefixed(space.libraryOf(name), name);
  }

  /// Whether [node] may be null, through an alias whose target may be included.
  bool nullable(TypeNode node) {
    if (node.nullable) return true;
    if (node is RefNode) {
      if (space.schemas[node.name] case AliasSchema(:final type)) {
        return nullable(type);
      }
    }
    return false;
  }

  /// The shape of [node], registering the inline types it reaches with [usage].
  Shape of(TypeNode node, {required List<String> usage}) {
    switch (node) {
      case ScalarNode(:final inlineEnum?):
        space.register(
          InlineEnumType(inlineEnum, usage: usage, unit: file.unit),
        );
        return _enum(inlineEnum.name, inlineEnum.valueType == 'integer');
      case ScalarNode(:final kind, :final format):
        return scalarShape(file, kind, format, sent: usage.contains('request'));
      case ArrayNode(:final items):
        final item = of(items, usage: usage);
        final itemNullable = nullable(items);
        if (item.binary) {
          throw PrinterError(
            '${space.key}: a list of bytes, which no request carries',
          );
        }
        return Shape(
          type: '${file.core('List')}<${item.spelled(nullable: itemNullable)}>',
          reader: Call(file.wire('listOf'), [
            itemNullable ? item.nullableReader(file) : item.reader,
          ]),
          writer: item.writer.identity
              ? const IdentityWriter()
              : ListWriter(item, itemNullable: itemNullable),
          deep: true,
        );
      case MapNode(:final values, :final keys):
        final value = of(values, usage: usage);
        final valueNullable = nullable(values);
        if (value.binary) {
          throw PrinterError(
            '${space.key}: a map of bytes, which no request carries',
          );
        }
        final valueReader = valueNullable
            ? value.nullableReader(file)
            : value.reader;
        final valueType = value.spelled(nullable: valueNullable);
        final writer = value.writer.identity
            ? const IdentityWriter()
            : MapWriter(value, valueNullable: valueNullable);
        switch (keys) {
          case null ||
              ScalarNode(
                kind: ScalarKind.string,
                inlineEnum: null,
                format: null,
              ):
            return Shape(
              type: '${file.core('Map')}<${file.core('String')}, $valueType>',
              reader: Call(file.wire('mapOf'), [valueReader]),
              writer: writer,
              deep: true,
            );
          case RefNode(:final name) when _isStringEnum(name):
            final key = refer(name);
            return Shape(
              type: '${file.core('Map')}<$key, $valueType>',
              reader: Call(file.wire('mapKeysOf'), [
                Atom('$key.fromJson'),
                valueReader,
              ]),
              writer: writer,
              deep: true,
            );
          default:
            throw PrinterError(
              '${space.key}: a map keyed by something other than a string',
            );
        }
      case InlineObjectNode(:final object):
        space.register(InlineObjectType(object, usage: usage, unit: file.unit));
        return _object(object.name);
      case InlineUnionNode(:final name):
        space.register(InlineUnionType(node, usage: usage, unit: file.unit));
        return _object(name, writes: 'toJson');
      case RefNode(:final name):
        return _ref(name, usage: usage);
      case NullNode() || AnyNode():
        return open(file);
    }
  }

  bool _isStringEnum(String name) =>
      space.schemas[name] is EnumSchema &&
      (space.schemas[name] as EnumSchema).valueType == 'string';

  Shape _ref(String name, {required List<String> usage}) {
    final schema = space.schemas[name];
    if (schema == null) {
      throw PrinterError('${space.key}: `$name` names no component');
    }
    if (schema.isEnvelope) {
      throw PrinterError(
        '${space.key}: `$name` is an envelope component, which is not printed',
      );
    }
    switch (schema) {
      case ObjectSchema() || UnionSchema():
        return _object(name);
      case EnumSchema(:final valueType):
        return _enum(name, valueType == 'integer');
      case AliasSchema(:final type):
        final target = of(type, usage: usage);
        if (nullable(type) || target.binary) return target;
        return Shape(
          type: refer(name),
          reader: target.reader,
          writer: target.writer,
          admitsNull: target.admitsNull,
          deep: target.deep,
          text: target.text,
        );
      case GeoJsonSchema(:final geometry):
        final hand = geometries[geometry];
        if (hand == null) {
          throw PrinterError(
            '${schema.path}: `$geometry` is not a GeoJSON geometry',
          );
        }
        final type = file.prefixed(Prefixed.rfc7946, hand);
        return Shape(
          type: type,
          reader: geometry == 'Geometry'
              ? Atom(file.wire('geometry'))
              : Atom('${file.wire('geometryOf')}<$type>'),
          writer: const MethodWriter('toJson'),
        );
    }
  }

  Shape _object(String name, {String writes = 'toJson'}) {
    final type = refer(name);
    return Shape(
      type: type,
      reader: Atom('$type.fromJson'),
      writer: MethodWriter(writes),
    );
  }

  Shape _enum(String name, bool integer) {
    final type = refer(name);
    return Shape(
      type: type,
      reader: Atom('$type.fromJson'),
      writer: const IdentityWriter(),
      text: integer ? (value) => '$value.toString()' : (value) => value,
    );
  }

  /// The hand-written GeoJSON type each geometry RFC 7946 names maps onto, which a printed type
  /// names wherever the contract names the geometry: the contract's `GeoJSON…` components are
  /// printed as no alias of their own (SPEC.md section 3).
  static const Map<String, String> geometries = {
    'Geometry': 'GeoJsonGeometry',
    'GeometryCollection': 'GeoJsonGeometryCollection',
    'LineString': 'GeoJsonLineString',
    'MultiLineString': 'GeoJsonMultiLineString',
    'MultiPoint': 'GeoJsonMultiPoint',
    'MultiPolygon': 'GeoJsonMultiPolygon',
    'Point': 'GeoJsonPoint',
    'Polygon': 'GeoJsonPolygon',
  };
}

/// The shape of a scalar of [kind] in [format], as [file] spells it, in a type a request
/// carries where [sent].
///
/// A web address is held as its text whatever the type: one a request carries is refused with no
/// scheme as the request's JSON is written, and one only an answer carries is written back as it
/// was read, so writing an answer's JSON never refuses what reading it kept.
Shape scalarShape(
  DartFile file,
  ScalarKind kind,
  String? format, {
  required bool sent,
}) {
  switch (kind) {
    case ScalarKind.string:
      switch (format) {
        case 'date-time':
          final write = file.wire('writeDateTime');
          return Shape(
            type: file.core('DateTime'),
            reader: Atom(file.wire('dateTime')),
            writer: FunctionWriter(write),
            text: (value) => '$write($value)',
          );
        case 'uri':
          // A web address is held as the text it was written in: the reader keeps an answer's
          // whatever it holds, and in a type a request carries the writer refuses one with no
          // scheme before any request.
          final type = file.prefixed(Prefixed.rfc3986, 'Url');
          if (!sent) {
            return Shape(
              type: type,
              reader: Atom(file.wire('url')),
              writer: const IdentityWriter(),
              text: (value) => value,
            );
          }
          final write = file.wire('writeUrl');
          return Shape(
            type: type,
            reader: Atom(file.wire('url')),
            writer: FunctionWriter(write),
            text: (value) => '$write($value)',
          );
        case 'binary':
          return Shape(
            type: file.prefixed(Prefixed.typedData, 'Uint8List'),
            reader: Atom(file.wire('bytes')),
            writer: const IdentityWriter(),
            deep: true,
            binary: true,
          );
        default:
          return Shape(
            type: file.core('String'),
            reader: Atom(file.wire('string')),
            writer: const IdentityWriter(),
            text: (value) => value,
          );
      }
    case ScalarKind.integer:
      return Shape(
        type: file.core('int'),
        reader: Atom(file.wire('integer')),
        writer: const IdentityWriter(),
        text: (value) => '$value.toString()',
      );
    case ScalarKind.number:
      return Shape(
        type: file.core('double'),
        reader: Atom(file.wire('number')),
        writer: const IdentityWriter(),
        text: (value) => '$value.toString()',
      );
    case ScalarKind.boolean:
      return Shape(
        type: file.core('bool'),
        reader: Atom(file.wire('boolean')),
        writer: const IdentityWriter(),
        text: (value) => '$value.toString()',
      );
  }
}

/// The open JSON value, which a value that is always null and a value of no declared type are.
Shape open(DartFile file) => Shape(
  type: '${file.core('Object')}?',
  reader: Atom(file.wire('any')),
  writer: const IdentityWriter(),
  admitsNull: true,
);

/// The value a `const` scalar or a discriminator fixes, [value], as a Dart expression of
/// [shape]'s type: an open vocabulary's member where [members] names one for it.
String constantOf(
  Object? value,
  Shape shape, {
  Map<Object?, String> members = const {},
}) {
  final literal = switch (value) {
    final String text => DartText.literal(text),
    final bool flag => '$flag',
    final int number => '$number',
    final double number when number == number.truncateToDouble() =>
      '${number.toInt()}',
    _ => throw PrinterError('a constant `$value` this printer cannot write'),
  };
  if (shape.reader case Atom(:final text) when text.endsWith('.fromJson')) {
    final member = members[value];
    return member == null ? '${shape.type}($literal)' : '${shape.type}.$member';
  }
  return literal;
}
