import 'json_reader.dart';
import 'operation.dart';

/// The Data API, as the model restates the SDL.
final class DataSurface {
  /// The surface as the model states it.
  const DataSurface({
    required this.origin,
    required this.endpoint,
    required this.operations,
    required this.objects,
    required this.inputs,
    required this.enums,
    required this.scalars,
  });

  /// Reads the surface.
  factory DataSurface.read(JsonReader reader) => DataSurface(
    origin: reader.string('origin'),
    endpoint: reader.string('endpoint'),
    operations: [
      for (final item in reader.objects('operations')) DataOperation.read(item),
    ],
    objects: [
      for (final item in reader.objects('objects'))
        DataObject.read(item, isInput: false),
    ],
    inputs: [
      for (final item in reader.objects('inputs'))
        DataObject.read(item, isInput: true),
    ],
    enums: [for (final item in reader.objects('enums')) DataEnum.read(item)],
    scalars: [
      for (final item in reader.objects('scalars')) DataScalar.read(item),
    ],
  );

  /// The API's origin.
  final String origin;

  /// The path every operation is posted to.
  final String endpoint;

  /// The queries and mutations the surface declares, in the model's order.
  final List<DataOperation> operations;

  /// Its object types.
  final List<DataObject> objects;

  /// Its input types.
  final List<DataObject> inputs;

  /// The enum types the surface declares, in the model's order.
  final List<DataEnum> enums;

  /// The custom scalars the surface declares, in the model's order.
  final List<DataScalar> scalars;
}

/// A GraphQL type reference: a named type or a list, each nullable or not.
sealed class DataType {
  const DataType({required this.nullable});

  /// Reads a type reference, refusing a `kind` this printer does not know.
  static DataType read(JsonReader reader) {
    final nullable = reader.optionalBool('nullable') ?? false;
    final kind = reader.string('kind');
    return switch (kind) {
      'ref' => NamedDataType(name: reader.string('name'), nullable: nullable),
      'array' => ListDataType(
        items: DataType.read(reader.object('items')),
        nullable: nullable,
      ),
      _ => throw reader.refuse(
        'a Data API type of kind `$kind`, which this printer does not know',
      ),
    };
  }

  /// Whether the value may be null.
  final bool nullable;
}

/// A named GraphQL type.
final class NamedDataType extends DataType {
  /// A reference to [name].
  const NamedDataType({required this.name, required super.nullable});

  /// The type's name.
  final String name;
}

/// A GraphQL list.
final class ListDataType extends DataType {
  /// A list of [items].
  const ListDataType({required this.items, required super.nullable});

  /// The items' type.
  final DataType items;
}

/// One field of a Data API object or input.
final class DataField {
  /// A field as the model states it.
  const DataField({
    required this.name,
    required this.type,
    required this.required,
    this.description,
    this.deprecated = false,
  });

  /// The field's name, as the Data API spells it.
  final String name;

  /// The type the field's value takes, as the Data API declares it.
  final DataType type;

  /// Whether a caller must send it: true only on an input, for a non-null field with no default.
  final bool required;

  /// The Data API's prose about the field, printed as its doc comment.
  final String? description;

  /// Whether the SDL deprecates it.
  final bool deprecated;
}

/// A Data API object type or input type.
final class DataObject {
  /// A type as the model states it.
  const DataObject({
    required this.name,
    required this.fields,
    this.description,
  });

  /// Reads a type.
  factory DataObject.read(JsonReader reader, {required bool isInput}) =>
      DataObject(
        name: reader.string('name'),
        description: reader.optionalString('description'),
        fields: [
          for (final item in reader.objects('fields'))
            DataField(
              name: item.string('name'),
              type: DataType.read(item.object('type')),
              required: isInput && item.boolean('required'),
              description: item.optionalString('description'),
              deprecated: item.optionalBool('deprecated') ?? false,
            ),
        ],
      );

  /// The object type's name, as the Data API spells it.
  final String name;

  /// The Data API's prose about the object type, printed as its doc comment.
  final String? description;

  /// Its fields, in the SDL's order.
  final List<DataField> fields;
}

/// A Data API enum, whose wire value is each member's name.
final class DataEnum {
  /// An enum as the model states it.
  const DataEnum({required this.name, required this.members, this.description});

  /// Reads an enum.
  factory DataEnum.read(JsonReader reader) => DataEnum(
    name: reader.string('name'),
    description: reader.optionalString('description'),
    members: [
      for (final item in reader.objects('members'))
        (
          name: item.string('name'),
          description: item.optionalString('description'),
          deprecated: item.optionalBool('deprecated') ?? false,
        ),
    ],
  );

  /// The enum's name, as the Data API spells it.
  final String name;

  /// The Data API's prose about the enum, printed as its doc comment.
  final String? description;

  /// Its members, in the SDL's order.
  final List<({String name, String? description, bool deprecated})> members;
}

/// A Data API scalar: one of GraphQL's own, or one the Data API declares with its wire form.
final class DataScalar {
  /// A scalar as the model states it.
  const DataScalar({
    required this.name,
    required this.builtin,
    this.wireKind,
    this.wireFormat,
    this.wireGeometry,
    this.description,
  });

  /// Reads a scalar, refusing a wire form this printer does not know.
  factory DataScalar.read(JsonReader reader) {
    final builtin = reader.optionalBool('builtin') ?? false;
    final wire = reader.optionalObject('wire');
    if (builtin == (wire != null)) {
      throw reader.refuse(
        'a scalar must be GraphQL\'s own or name its wire form',
      );
    }
    String? kind;
    String? format;
    String? geometry;
    if (wire != null) {
      kind = wire.string('kind');
      switch (kind) {
        case 'string':
          format = wire.optionalString('format');
        case 'geojson':
          geometry = wire.string('geometry');
        default:
          throw wire.refuse(
            'a scalar\'s wire of kind `$kind`, which this printer does not know',
          );
      }
    }
    return DataScalar(
      name: reader.string('name'),
      builtin: builtin,
      wireKind: kind,
      wireFormat: format,
      wireGeometry: geometry,
      description: reader.optionalString('description'),
    );
  }

  /// The scalar's name, as the Data API spells it.
  final String name;

  /// Whether it is one of GraphQL's own.
  final bool builtin;

  /// `string` or `geojson`, for a declared scalar.
  final String? wireKind;

  /// The string format a declared string scalar travels in.
  final String? wireFormat;

  /// The geometry a declared GeoJSON scalar is.
  final String? wireGeometry;

  /// The Data API's prose about the scalar, printed as its doc comment.
  final String? description;
}

/// One field of a Data API operation's selection tree.
final class SelectionField {
  /// A field, with its own fields where it is an object.
  const SelectionField({required this.name, this.fields});

  /// The field's name, as a selection writes it.
  final String name;

  /// Its fields, in the SDL's order, or `null` for a leaf.
  final List<SelectionField>? fields;
}

/// One Data API operation.
final class DataOperation {
  /// An operation as the model states it.
  const DataOperation({
    required this.name,
    required this.input,
    required this.inputType,
    required this.resultType,
    required this.scopes,
    required this.timeoutMs,
    required this.credentials,
    required this.successResponses,
    required this.selection,
    required this.document,
    this.description,
    this.deprecated = false,
  });

  /// Reads an operation: its credential facts and its success as a REST operation's are read, so
  /// the printer states none of them on its own.
  factory DataOperation.read(JsonReader reader) => DataOperation(
    name: reader.string('name'),
    input: reader.string('input'),
    inputType: reader.string('inputType'),
    resultType: reader.string('resultType'),
    scopes: reader.strings('scopes'),
    timeoutMs: reader.integer('timeoutMs'),
    credentials: Credentials.read(reader.object('credentials')),
    successResponses: SuccessResponse.readAll(reader.object('success')),
    selection: _tree(reader.objects('selection')),
    document: reader.string('document'),
    description: reader.optionalString('description'),
    deprecated: reader.optionalBool('deprecated') ?? false,
  );

  static List<SelectionField> _tree(List<JsonReader> items) => [
    for (final item in items)
      SelectionField(
        name: item.string('name'),
        fields: item.has('fields') ? _tree(item.objects('fields')) : null,
      ),
  ];

  /// The field on the root, which is the printed method's name.
  final String name;

  /// The input type's name.
  final String input;

  /// The GraphQL type of `$input`, as the document declares it.
  final String inputType;

  /// The result type's name.
  final String resultType;

  /// The publishable-key scopes any one of which reaches it.
  final List<String> scopes;

  /// The budget the SDL states for every operation.
  final int timeoutMs;

  /// The six credential facts it declares.
  final Credentials credentials;

  /// The statuses its success answers with, each with the headers it declares.
  final List<SuccessResponse> successResponses;

  /// Every field of its result, in the SDL's order.
  final List<SelectionField> selection;

  /// The exact document sent when a caller narrows nothing.
  final String document;

  /// The Data API's prose about the operation, printed as its doc comment.
  final String? description;

  /// Whether the SDL deprecates it.
  final bool deprecated;
}
