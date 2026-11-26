import '../model/printer_error.dart';
import '../model/property.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'printed_files.dart';

/// One surface's namespace: its library, the directory its types are printed in, its
/// components, and the types the model writes inline, registered as the printer meets them, each
/// in the unit of a client it belongs to.
final class Space {
  /// The namespace of the surface keyed [key], its admin unit's types in [adminLibrary] where it
  /// holds any.
  Space({
    required this.key,
    required this.library,
    required this.directory,
    required this.title,
    required List<Schema> schemas,
    this.adminLibrary,
  }) {
    for (final schema in schemas) {
      if (this.schemas.containsKey(schema.name)) {
        throw PrinterError('$key: two components named `${schema.name}`');
      }
      if (!DartText.isTypeName(schema.name)) {
        throw PrinterError(
          '${schema.path}: `${schema.name}` is no name Dart can spell',
        );
      }
      this.schemas[schema.name] = schema;
    }
    for (final schema in schemas) {
      if (schema case UnionSchema(:final members, :final discriminator)
          when !schema.isEnvelope) {
        for (final member in members) {
          final target = this.schemas[member.type];
          if (target is! ObjectSchema || target.isEnvelope) {
            throw PrinterError(
              '${schema.path}: the member `${member.type}` is not an object component',
            );
          }
          final named = target.properties
              .where((property) => property.name == discriminator)
              .firstOrNull;
          if (named == null ||
              !named.required ||
              named.discriminatorValue != member.value) {
            throw PrinterError(
              '${schema.path}: `${member.type}` names itself by no required '
              '`$discriminator` of `${member.value}`',
            );
          }
          unionsOf.putIfAbsent(member.type, () => []).add(schema.name);
        }
      }
    }
  }

  /// `rest`, `tiles` or `data`.
  final String key;

  /// The library of the core's types, `rest_schema`.
  final Prefixed library;

  /// The library of the admin unit's types, `admin_schema`, or `null` for a surface that holds
  /// none.
  final Prefixed? adminLibrary;

  /// The library the types of [unit] are published by.
  Prefixed libraryOfUnit(Unit unit) => switch (unit) {
    Unit.core => library,
    Unit.admin =>
      adminLibrary ??
          (throw PrinterError('$key: the admin unit holds nothing of $key')),
  };

  /// The library [name], a type of the namespace, is published by: its unit's.
  Prefixed libraryOf(String name) => switch (unitOf(name)) {
    Unit.core => library,
    Unit.admin =>
      adminLibrary ??
          (throw PrinterError(
            '$key: `$name` is of the admin unit, which $key holds nothing of',
          )),
  };

  /// The directory its types are printed in, under the generated directory.
  final String directory;

  /// What the surface is, for documentation: `the Map Studio API`.
  final String title;

  /// The components, by name.
  final Map<String, Schema> schemas = {};

  /// The discriminated unions each object component is a member of.
  final Map<String, List<String>> unionsOf = {};

  /// The inline types met so far, by name.
  final Map<String, InlineType> inline = {};

  /// The names the printer synthesized in this namespace, queries, bodies and unknown members,
  /// each with the unit of what it was synthesized for.
  final Map<String, Unit> synthesized = {};

  /// Whether the namespace prints [name], which a synthesized name may then not take.
  bool holds(String name) =>
      schemas.containsKey(name) ||
      inline.containsKey(name) ||
      synthesized.containsKey(name);

  /// Registers an inline [type], refusing a name a component holds or another inline type of a
  /// different shape holds.
  ///
  /// The core is printed whole before the admin unit (SPEC.md section 3), so an inline type the
  /// core reaches is registered by the core first and stays the core's whatever reaches it after;
  /// one the core reaches only after the admin unit placed it is refused, since a file of the core
  /// cannot import it.
  void register(InlineType type) {
    final name = type.name;
    if (!DartText.isTypeName(name)) {
      throw PrinterError('${type.path}: `$name` is no name Dart can spell');
    }
    if (schemas.containsKey(name) || synthesized.containsKey(name)) {
      throw PrinterError(
        '${type.path}: an inline type named `$name` beside a type of that name',
      );
    }
    final existing = inline[name];
    if (existing == null) {
      inline[name] = type;
      return;
    }
    if (existing.signature != type.signature) {
      throw PrinterError(
        '${type.path}: two inline types named `$name` of different shapes',
      );
    }
    if (existing.unit == Unit.admin && type.unit == Unit.core) {
      throw PrinterError(
        '${type.path}: `$name` is reached by the core after the admin unit placed it',
      );
    }
    if (type.usage.any((usage) => !existing.usage.contains(usage))) {
      if (existing.printed) {
        throw PrinterError(
          '${type.path}: `$name` is reached by a ${type.usage} after it was printed',
        );
      }
      existing.usage = {...existing.usage, ...type.usage}.toList();
    }
  }

  /// Claims a name the printer synthesizes for something of [unit], refusing one a component, an
  /// inline type or another synthesized type holds.
  void synthesize(String name, String site, Unit unit) {
    if (!DartText.isTypeName(name)) {
      throw PrinterError('$site: `$name` is no name Dart can spell');
    }
    if (holds(name)) {
      throw PrinterError(
        '$site: the name `$name` it synthesizes is already held in $key',
      );
    }
    synthesized[name] = unit;
  }

  /// The unit [name], a type of the namespace, is printed in: a component's the model states, and
  /// an inline or a synthesized type's that of what reached it.
  Unit unitOf(String name) {
    final unit = schemas[name]?.unit ?? inline[name]?.unit ?? synthesized[name];
    if (unit == null) throw PrinterError('$key: `$name` names no type');
    return unit;
  }

  /// The path of [name]'s file, from the directory the packages sit in, in its unit's package.
  String fileOf(String name) =>
      unitOf(name)
          .at('lib/src/generated/$directory/${DartText.snakeCase(name)}.dart');
}

/// A type the model writes inline and names from where it sits.
sealed class InlineType {
  InlineType({
    required this.name,
    required this.usage,
    required this.unit,
    required this.path,
    required this.signature,
  });

  /// The name the model gives it.
  final String name;

  /// Whether it is sent in a request, received in a response, or both.
  List<String> usage;

  /// The unit it is printed in: the unit of what reached it first, which is the core's wherever
  /// the core reaches it.
  final Unit unit;

  /// Where it was first met.
  final String path;

  /// Its shape, written out, which two registrations of one name must share.
  final String signature;

  /// Whether its file was printed.
  bool printed = false;
}

/// An inline object, or a `multipart/form-data` body the contract writes inline.
final class InlineObjectType extends InlineType {
  /// An inline object met at [path].
  InlineObjectType(
    this.object, {
    required super.usage,
    required super.unit,
    this.isForm = false,
    this.partTypes = const {},
  }) : super(
         name: object.name,
         path: object.path,
         signature: describeProperties(object.properties),
       );

  /// The inline object the type is printed from.
  final InlineObject object;

  /// Whether it is a form, whose properties become its parts.
  final bool isForm;

  /// The media type each of a form's parts carries where its caller names none, by the part's
  /// property, as the model's `encoding` states it.
  final Map<String, String> partTypes;
}

/// An inline closed set of values.
final class InlineEnumType extends InlineType {
  /// An inline set met at its path.
  InlineEnumType(this.values, {required super.usage, required super.unit})
    : super(
        name: values.name,
        path: values.path,
        signature: '${values.valueType}${values.values}${values.names}',
      );

  /// The inline enum's values, which the type is printed from.
  final InlineEnum values;
}

/// An inline union with no discriminator.
final class InlineUnionType extends InlineType {
  /// An inline union met at its path.
  InlineUnionType(this.union, {required super.usage, required super.unit})
    : super(
        name: union.name,
        path: union.path,
        signature: union.members.map(describe).join('|'),
      );

  /// The inline union node the type is printed from.
  final InlineUnionNode union;
}

/// [node]'s shape written out, for comparing two registrations of one inline name.
String describe(TypeNode node) {
  final shape = switch (node) {
    ScalarNode(
      :final kind,
      :final format,
      :final constValue,
      :final inlineEnum,
    ) =>
      '${kind.name}($format,$constValue,${inlineEnum?.name})',
    ArrayNode(:final items) => '[${describe(items)}]',
    MapNode(:final values, :final keys) =>
      '{${keys == null ? '' : describe(keys)}:${describe(values)}}',
    InlineObjectNode(:final object) =>
      'object ${object.name}(${describeProperties(object.properties)})',
    InlineUnionNode(:final name, :final members) =>
      'union $name(${members.map(describe).join('|')})',
    RefNode(:final name) => 'ref $name',
    NullNode() => 'null',
    AnyNode() => 'any',
  };
  return node.nullable ? '$shape?' : shape;
}

/// [properties] written out, for comparing two registrations of one inline name.
String describeProperties(List<Property> properties) => [
  for (final property in properties)
    '${property.name}${property.required ? '!' : ''}:${describe(property.type)}',
].join(',');
