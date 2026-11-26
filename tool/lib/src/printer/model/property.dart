import 'json_reader.dart';
import 'type_node.dart';

/// One property of an object component or an inline object.
final class Property {
  /// A property as the model states it.
  const Property({
    required this.name,
    required this.required,
    required this.type,
    this.description,
    this.from,
    this.discriminatorValue,
    this.readOnly = false,
    this.writeOnly = false,
    this.deprecated = false,
    this.hasDefault = false,
  });

  /// Reads a property.
  factory Property.read(JsonReader reader) {
    final readOnly = reader.optionalBool('readOnly') ?? false;
    final writeOnly = reader.optionalBool('writeOnly') ?? false;
    if (readOnly && writeOnly) {
      throw reader.refuse('both read-only and write-only');
    }
    return Property(
      name: reader.string('name'),
      required: reader.boolean('required'),
      type: TypeNode.read(reader.object('type')),
      description: reader.optionalString('description'),
      from: reader.optionalString('from'),
      discriminatorValue: reader.optionalString('discriminatorValue'),
      readOnly: readOnly,
      writeOnly: writeOnly,
      deprecated: reader.optionalBool('deprecated') ?? false,
      hasDefault: reader.has('default'),
    );
  }

  /// The property's name, as the wire spells it.
  final String name;

  /// Whether the contract requires it.
  final bool required;

  /// The type the property's value takes, as the model describes it.
  final TypeNode type;

  /// The contract's prose about the property, printed as its doc comment.
  final String? description;

  /// The component it is inherited from, in a composed component.
  final String? from;

  /// The value naming this member of its union, on a union member's discriminator property.
  final String? discriminatorValue;

  /// Whether the server writes it and a request never sends it.
  final bool readOnly;

  /// Whether a request sends it and the server never answers it.
  final bool writeOnly;

  /// Whether the contract deprecates it.
  final bool deprecated;

  /// Whether the bundle states a default, which the server applies.
  final bool hasDefault;
}
