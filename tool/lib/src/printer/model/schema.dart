import 'json_reader.dart';
import 'property.dart';
import 'type_node.dart';
import 'unit.dart';

/// A component of an OpenAPI surface.
sealed class Schema {
  const Schema({
    required this.name,
    required this.usage,
    required this.unit,
    required this.isEnvelope,
    required this.path,
    this.description,
  });

  /// Reads a component, refusing a `kind` this printer does not know.
  static Schema read(JsonReader reader) {
    final name = reader.string('name');
    final usage = reader.strings('usage');
    for (final item in usage) {
      if (item != 'request' && item != 'response') {
        throw reader.refuse(
          'a usage `$item`, which this printer does not know',
          'usage',
        );
      }
    }
    final role = reader.optionalString('role');
    if (role != null && role != 'envelope') {
      throw reader.refuse(
        'a role `$role`, which this printer does not know',
        'role',
      );
    }
    final isEnvelope = role == 'envelope';
    final unit = Unit.read(reader);
    final description = reader.optionalString('description');
    final kind = reader.string('kind');
    switch (kind) {
      case 'object':
        final closed = reader.optionalBool('closed') ?? false;
        final allowsOtherKeys = reader.has('additional');
        if (closed && allowsOtherKeys) {
          throw reader.refuse('a component both closed and open to other keys');
        }
        final extendsNames = reader.optionalStrings('extends');
        final properties = [
          for (final item in reader.optionalObjects('properties'))
            Property.read(item),
        ];
        for (final property in properties) {
          final parent = property.from;
          if (parent != null && !extendsNames.contains(parent)) {
            throw reader.refuse(
              '`${property.name}` is inherited from `$parent`, which it does not extend',
            );
          }
          if (property.readOnly && usage.contains('request')) {
            throw reader.refuse(
              '`${property.name}` is read-only on a component a request sends',
            );
          }
          if (property.writeOnly && usage.contains('response')) {
            throw reader.refuse(
              '`${property.name}` is write-only on a component a response carries',
            );
          }
        }
        return ObjectSchema(
          name: name,
          usage: usage,
          unit: unit,
          isEnvelope: isEnvelope,
          description: description,
          path: reader.path,
          properties: properties,
          extendsNames: extendsNames,
          closed: closed,
          allowsOtherKeys: allowsOtherKeys,
        );
      case 'enum':
        final valueType = reader.string('valueType');
        if (valueType != 'string' && valueType != 'integer') {
          throw reader.refuse(
            'an enum of `$valueType`, which this printer does not know',
            'valueType',
          );
        }
        return EnumSchema(
          name: name,
          usage: usage,
          unit: unit,
          isEnvelope: isEnvelope,
          description: description,
          path: reader.path,
          valueType: valueType,
          members: [
            for (final item in reader.objects('members')) EnumMember.read(item),
          ],
        );
      case 'union':
        return UnionSchema(
          name: name,
          usage: usage,
          unit: unit,
          isEnvelope: isEnvelope,
          description: description,
          path: reader.path,
          discriminator: reader.string('discriminator'),
          members: [
            for (final item in reader.objects('members'))
              UnionMember(
                value: item.string('value'),
                type: item.string('type'),
              ),
          ],
        );
      case 'alias':
        return AliasSchema(
          name: name,
          usage: usage,
          unit: unit,
          isEnvelope: isEnvelope,
          description: description,
          path: reader.path,
          type: TypeNode.read(reader.object('type')),
        );
      case 'geojson':
        return GeoJsonSchema(
          name: name,
          usage: usage,
          unit: unit,
          isEnvelope: isEnvelope,
          description: description,
          path: reader.path,
          geometry: reader.string('geometry'),
        );
      default:
        throw reader.refuse(
          'a component of kind `$kind`, which this printer does not know',
        );
    }
  }

  /// The component's name.
  final String name;

  /// Whether it is sent in a `request`, received in a `response`, or both.
  final List<String> usage;

  /// The unit of a client it belongs to, which the model states.
  final Unit unit;

  /// Whether it is part of the response envelope every operation shares, which an SDK declares
  /// once by hand and the printer does not print.
  final bool isEnvelope;

  /// The contract's prose about the schema, printed as its doc comment.
  final String? description;

  /// Where it sits, for refusals.
  final String path;

  /// Whether a request sends it.
  bool get sentByRequest => usage.contains('request');
}

/// An object component, a composed one flattened parents first.
final class ObjectSchema extends Schema {
  /// An object as the model states it.
  const ObjectSchema({
    required super.name,
    required super.usage,
    required super.unit,
    required super.isEnvelope,
    required super.path,
    required this.properties,
    required this.extendsNames,
    required this.closed,
    required this.allowsOtherKeys,
    super.description,
  });

  /// Its properties, in the contract's order.
  final List<Property> properties;

  /// The components it is composed from.
  final List<String> extendsNames;

  /// Whether it refuses every key it does not declare.
  final bool closed;

  /// Whether it lets keys it does not name through.
  final bool allowsOtherKeys;
}

/// An enum component: an open vocabulary on the wire.
final class EnumSchema extends Schema {
  /// An enum as the model states it.
  const EnumSchema({
    required super.name,
    required super.usage,
    required super.unit,
    required super.isEnvelope,
    required super.path,
    required this.valueType,
    required this.members,
    super.description,
  });

  /// `string` or `integer`.
  final String valueType;

  /// Its members, in the contract's order.
  final List<EnumMember> members;
}

/// One member of an enum component.
final class EnumMember {
  /// A member as the model states it.
  const EnumMember({
    required this.value,
    required this.name,
    this.description,
    this.includes = const [],
    this.needs = const [],
    this.deprecated = false,
  });

  /// Reads a member.
  factory EnumMember.read(JsonReader reader) => EnumMember(
    value: reader.raw('value'),
    name: reader.string('name'),
    description: reader.optionalString('description'),
    includes: reader.optionalStrings('includes'),
    needs: reader.optionalStrings('needs'),
    deprecated: reader.optionalBool('deprecated') ?? false,
  );

  /// The wire value: a string, or an integer for an enum of integers.
  final Object? value;

  /// The name `x-enum-varnames` gives it.
  final String name;

  /// The contract's prose about the member, printed as its doc comment.
  final String? description;

  /// The scopes a key carrying it reaches as well, from `x-pkey-scope-includes`.
  final List<String> includes;

  /// The scopes a key carrying it carries beside it, from `x-pkey-scope-needs`.
  final List<String> needs;

  /// Whether the contract deprecates it.
  final bool deprecated;
}

/// A discriminated union component.
final class UnionSchema extends Schema {
  /// A union as the model states it.
  const UnionSchema({
    required super.name,
    required super.usage,
    required super.unit,
    required super.isEnvelope,
    required super.path,
    required this.discriminator,
    required this.members,
    super.description,
  });

  /// The property every member names itself by.
  final String discriminator;

  /// Its members, in the contract's order.
  final List<UnionMember> members;
}

/// One member of a discriminated union.
final class UnionMember {
  /// A member as the model states it.
  const UnionMember({required this.value, required this.type});

  /// The discriminator's value naming it.
  final String value;

  /// The object component it is.
  final String type;
}

/// An alias component: another type under this name.
final class AliasSchema extends Schema {
  /// An alias as the model states it.
  const AliasSchema({
    required super.name,
    required super.usage,
    required super.unit,
    required super.isEnvelope,
    required super.path,
    required this.type,
    super.description,
  });

  /// The type it names.
  final TypeNode type;
}

/// One of RFC 7946's shapes, which the SDK declares once by hand.
final class GeoJsonSchema extends Schema {
  /// A geometry component as the model states it.
  const GeoJsonSchema({
    required super.name,
    required super.usage,
    required super.unit,
    required super.isEnvelope,
    required super.path,
    required this.geometry,
    super.description,
  });

  /// The geometry RFC 7946 names.
  final String geometry;
}
