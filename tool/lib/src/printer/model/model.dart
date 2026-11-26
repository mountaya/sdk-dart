import 'dart:convert';

import 'data_surface.dart';
import 'json_reader.dart';
import 'operation.dart';
import 'printer_error.dart';
import 'schema.dart';
import 'unit.dart';

/// `sdk/model.json`: the bundles and the SDL restated as one language-neutral document, which the
/// printer reads and nothing else does.
final class Model {
  /// A model as read.
  const Model({
    required this.modelVersion,
    required this.contract,
    required this.rest,
    required this.tiles,
    required this.data,
  });

  /// Reads the model's text, refusing a `modelVersion` this printer was not written for.
  factory Model.parse(String text) => Model.read(jsonDecode(text));

  /// Reads the model's decoded JSON.
  factory Model.read(Object? json) {
    final reader = JsonReader.root(json, 'model');
    final version = reader.integer('modelVersion');
    if (version != supportedVersion) {
      throw PrinterError(
        'sdk/model.json is modelVersion $version, and this printer reads $supportedVersion',
      );
    }
    return Model(
      modelVersion: version,
      contract: reader.string('contract'),
      rest: ApiSurface.read(reader.object('rest'), 'rest'),
      tiles: ApiSurface.read(reader.object('tiles'), 'tiles'),
      data: DataSurface.read(reader.object('data')),
    );
  }

  /// The one `modelVersion` this printer was written for.
  static const int supportedVersion = 2;

  /// The version of the model's format.
  final int modelVersion;

  /// The contract's tag.
  final String contract;

  /// The Map Studio API.
  final ApiSurface rest;

  /// The Tile API.
  final ApiSurface tiles;

  /// The Data API.
  final DataSurface data;
}

/// One OpenAPI surface of the model.
final class ApiSurface {
  /// A surface as read.
  const ApiSurface({
    required this.key,
    required this.origin,
    required this.operations,
    required this.templates,
    required this.schemas,
    required this.webhooks,
  });

  /// Reads the surface the model keys [key].
  factory ApiSurface.read(JsonReader reader, String key) {
    final templates = [
      for (final item in reader.optionalObjects('templates'))
        Operation.read(item),
    ];
    for (final template in templates) {
      if (template.success is! BinarySuccess) {
        throw PrinterError('${template.site}: a template that is not binary');
      }
    }
    return ApiSurface(
      key: key,
      origin: reader.string('origin'),
      operations: [
        for (final item in reader.objects('operations')) Operation.read(item),
      ],
      templates: templates,
      schemas: [
        for (final item in reader.objects('schemas')) Schema.read(item),
      ],
      webhooks: [
        for (final item in reader.optionalObjects('webhooks'))
          Webhook.read(item),
      ],
    );
  }

  /// `rest` or `tiles`.
  final String key;

  /// The surface's default origin.
  final String origin;

  /// Its operations, in the model's order.
  final List<Operation> operations;

  /// The routes marked `x-sdk-ignore`, which no method binds.
  final List<Operation> templates;

  /// The schemas under the surface's `components`, each printed as a type of its own.
  final List<Schema> schemas;

  /// The webhook events it delivers, in the order of their `type`.
  final List<Webhook> webhooks;
}

/// One webhook event type a surface delivers.
final class Webhook {
  /// An entry as the model states it.
  const Webhook({
    required this.type,
    required this.unit,
    required this.envelope,
    required this.object,
    required this.previousAttributes,
    required this.site,
    this.summary,
    this.description,
  });

  /// Reads an entry.
  factory Webhook.read(JsonReader reader) => Webhook(
    type: reader.string('type'),
    unit: Unit.read(reader),
    envelope: reader.string('envelope'),
    object: reader.string('object'),
    previousAttributes: reader.optionalStrings('previousAttributes'),
    summary: reader.optionalString('summary'),
    description: reader.optionalString('description'),
    site: reader.path,
  );

  /// The event type its payload is narrowed to.
  final String type;

  /// The unit of a client that receives it, which the model states.
  final Unit unit;

  /// The component every payload is.
  final String envelope;

  /// The component its `data.object` holds.
  final String object;

  /// The fields its `data.previous_attributes` can carry.
  final List<String> previousAttributes;

  /// The contract's one-line summary of the webhook, which opens its doc comment.
  final String? summary;

  /// The contract's prose about the webhook, printed as its doc comment.
  final String? description;

  /// Where it sits, for refusals.
  final String site;
}
