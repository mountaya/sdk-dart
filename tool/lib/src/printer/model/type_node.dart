import 'json_reader.dart';
import 'property.dart';

/// One type node of an OpenAPI surface of the model: `nullable` may sit on any of them, and it is
/// the one flag every encoding of "may be null" arrives as.
sealed class TypeNode {
  const TypeNode({required this.nullable});

  /// Whether the value may be null.
  final bool nullable;

  /// Reads a type node, refusing a `kind` this printer does not know.
  static TypeNode read(JsonReader reader) {
    final nullable = reader.optionalBool('nullable') ?? false;
    final kind = reader.string('kind');
    switch (kind) {
      case 'string' || 'integer' || 'number' || 'boolean':
        final format = reader.optionalString('format');
        InlineEnum? inlineEnum;
        if (reader.has('enum')) {
          final name = reader.optionalString('name');
          if (name == null) {
            throw reader.refuse('an inline set of values with no `name`');
          }
          final values = reader.values('enum');
          final names = reader.has('enumNames')
              ? reader.strings('enumNames')
              : null;
          if (names != null && names.length != values.length) {
            throw reader.refuse(
              'names ${names.length} of ${values.length} values: one name to a value, in their '
                  'order',
              'enumNames',
            );
          }
          inlineEnum = InlineEnum(
            name: name,
            valueType: kind,
            values: values,
            names: names,
            path: reader.path,
          );
        }
        final constValue = reader.raw('const');
        return ScalarNode(
          kind: ScalarKind.values.byName(kind),
          format: format,
          constValue: constValue,
          inlineEnum: inlineEnum,
          nullable: nullable,
        );
      case 'array':
        return ArrayNode(
          items: TypeNode.read(reader.object('items')),
          nullable: nullable,
        );
      case 'map':
        final keys = reader.optionalObject('keys');
        return MapNode(
          values: TypeNode.read(reader.object('values')),
          keys: keys == null ? null : TypeNode.read(keys),
          nullable: nullable,
        );
      case 'object':
        return InlineObjectNode(InlineObject.read(reader), nullable: nullable);
      case 'union':
        return InlineUnionNode(
          name: reader.string('name'),
          members: [
            for (final member in reader.objects('members'))
              TypeNode.read(member),
          ],
          nullable: nullable,
          path: reader.path,
        );
      case 'ref':
        return RefNode(name: reader.string('name'), nullable: nullable);
      case 'null':
        return NullNode(nullable: nullable);
      case 'any':
        return AnyNode(nullable: nullable);
      default:
        throw reader.refuse(
          'a type of kind `$kind`, which this printer does not know',
        );
    }
  }
}

/// The four scalar kinds of the model.
enum ScalarKind {
  /// The model's `string`, printed as `String` unless its format names another type.
  string,

  /// The model's `integer`, printed as `int`.
  integer,

  /// The model's `number`, printed as `double`.
  number,

  /// The model's `boolean`, printed as `bool`.
  boolean,
}

/// A `string`, `integer`, `number` or `boolean` node.
final class ScalarNode extends TypeNode {
  /// A scalar as the model states it.
  const ScalarNode({
    required this.kind,
    required super.nullable,
    this.format,
    this.constValue,
    this.inlineEnum,
  });

  /// The scalar's kind.
  final ScalarKind kind;

  /// The `format`, as the bundle spells it.
  final String? format;

  /// The fixed value of a `const` node, as JSON decoded it.
  final Object? constValue;

  /// The inline closed set the node names, where it names one.
  final InlineEnum? inlineEnum;
}

/// An inline closed set of values, which the model names from where it sits.
final class InlineEnum {
  /// A set as the model states it.
  const InlineEnum({
    required this.name,
    required this.valueType,
    required this.values,
    required this.path,
    this.names,
  });

  /// The name the model gives it.
  final String name;

  /// The scalar kind of its values.
  final String valueType;

  /// The values, in the contract's order.
  final List<Object?> values;

  /// The name `x-enum-varnames` gives each value, as the model's `enumNames` carries them, one to
  /// a value and in the values' order; `null` where the contract names none.
  final List<String>? names;

  /// Where it sits, for refusals.
  final String path;
}

/// A node of the model's `array` kind: a list of [items], printed as a Dart `List`.
final class ArrayNode extends TypeNode {
  /// An array of [items].
  const ArrayNode({required this.items, required super.nullable});

  /// The items' type.
  final TypeNode items;
}

/// A `map` node, keyed by strings unless [keys] constrains them.
final class MapNode extends TypeNode {
  /// A map of [values].
  const MapNode({required this.values, required super.nullable, this.keys});

  /// The values' type.
  final TypeNode values;

  /// The keys' type, where the bundle constrains them.
  final TypeNode? keys;
}

/// A node of an `object` the model declares in place rather than among its components, printed
/// as a class of its own.
final class InlineObjectNode extends TypeNode {
  /// The node of [object].
  const InlineObjectNode(this.object, {required super.nullable});

  /// The object written inline.
  final InlineObject object;
}

/// An inline object, named by the model from where it sits.
final class InlineObject {
  /// An object as the model states it.
  const InlineObject({
    required this.name,
    required this.properties,
    required this.closed,
    required this.allowsOtherKeys,
    required this.path,
  });

  /// Reads an inline object node.
  factory InlineObject.read(JsonReader reader) {
    final closed = reader.optionalBool('closed') ?? false;
    final allowsOtherKeys = reader.has('additional');
    if (closed && allowsOtherKeys) {
      throw reader.refuse('an object both closed and open to other keys');
    }
    return InlineObject(
      name: reader.string('name'),
      properties: [
        for (final item in reader.optionalObjects('properties'))
          Property.read(item),
      ],
      closed: closed,
      allowsOtherKeys: allowsOtherKeys,
      path: reader.path,
    );
  }

  /// The name the model gives it.
  final String name;

  /// Its properties, in the contract's order.
  final List<Property> properties;

  /// Whether it refuses every key it does not declare.
  final bool closed;

  /// Whether it lets keys it does not name through.
  final bool allowsOtherKeys;

  /// Where it sits, for refusals.
  final String path;
}

/// An inline `union` with no discriminator, read by trying its members in order.
final class InlineUnionNode extends TypeNode {
  /// A union as the model states it.
  const InlineUnionNode({
    required this.name,
    required this.members,
    required super.nullable,
    required this.path,
  });

  /// The name the model gives it.
  final String name;

  /// Its members, in the contract's order.
  final List<TypeNode> members;

  /// Where it sits, for refusals.
  final String path;
}

/// A `ref` node, naming a component of the same surface.
final class RefNode extends TypeNode {
  /// A reference to [name].
  const RefNode({required this.name, required super.nullable});

  /// The component's name.
  final String name;
}

/// A `null` node: a value that is always null.
final class NullNode extends TypeNode {
  /// The node of the bundle's `null` type, [nullable] as the schema states it.
  const NullNode({required super.nullable});
}

/// An `any` node: the bundle declares no type.
final class AnyNode extends TypeNode {
  /// The node of a value the bundle types as nothing, [nullable] as the schema states it.
  const AnyNode({required super.nullable});
}
