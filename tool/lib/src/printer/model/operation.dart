import 'json_reader.dart';
import 'type_node.dart';
import 'unit.dart';

/// One operation, or one template, of an OpenAPI surface.
final class Operation {
  /// An operation as the model states it.
  const Operation({
    required this.operationId,
    required this.method,
    required this.path,
    required this.unit,
    required this.idempotent,
    required this.idempotencyKey,
    required this.conditional,
    required this.notModified,
    required this.credentials,
    required this.pathParameters,
    required this.queryParameters,
    required this.headerParameters,
    required this.success,
    required this.successResponses,
    required this.errors,
    required this.tasks,
    required this.site,
    this.namespace,
    this.scope,
    this.timeoutMs,
    this.pagination,
    this.requestBody,
    this.summary,
    this.description,
    this.deprecated = false,
  });

  /// Reads an operation.
  factory Operation.read(JsonReader reader) {
    final success = reader.object('success');
    final kind = success.string('kind');
    final Success parsed;
    switch (kind) {
      case 'envelope':
        final data = success.optionalObject('data');
        final metadata = success.optionalObject('metadata');
        parsed = EnvelopeSuccess(
          data: data == null ? null : TypeNode.read(data.object('type')),
          metadata: metadata == null
              ? null
              : DeclaredMetadata(
                  required: metadata.boolean('required'),
                  type: TypeNode.read(metadata.object('type')),
                ),
        );
      case 'event-stream':
        parsed = EventStreamSuccess(
          event: TypeNode.read(success.object('event')),
        );
      case 'binary':
        parsed = BinarySuccess(
          mediaTypes: success.strings('mediaTypes'),
          documents: [
            for (final item in success.optionalObjects('documents'))
              (
                mediaType: item.string('mediaType'),
                type: TypeNode.read(item.object('type')),
              ),
          ],
        );
      default:
        throw success.refuse(
          'a success of kind `$kind`, which this printer does not know',
        );
    }
    final responses = SuccessResponse.readAll(success);
    final body = reader.optionalObject('requestBody');
    final pagination = reader.optionalObject('pagination');
    return Operation(
      operationId: reader.string('operationId'),
      method: reader.string('method'),
      path: reader.string('path'),
      unit: Unit.read(reader),
      namespace: reader.optionalString('namespace'),
      scope: reader.optionalString('scope'),
      idempotent: reader.boolean('idempotent'),
      timeoutMs: reader.optionalInt('timeoutMs'),
      idempotencyKey: reader.optionalBool('idempotencyKey') ?? false,
      conditional: reader.optionalBool('conditional') ?? false,
      notModified: reader.optionalBool('notModified') ?? false,
      credentials: Credentials.read(reader.object('credentials')),
      pathParameters: [
        for (final item in reader.optionalObjects('pathParameters'))
          Parameter.read(item, alwaysRequired: true),
      ],
      queryParameters: [
        for (final item in reader.optionalObjects('queryParameters'))
          Parameter.read(item),
      ],
      headerParameters: [
        for (final item in reader.optionalObjects('headerParameters'))
          Parameter.read(item),
      ],
      pagination: pagination == null
          ? null
          : Pagination(
              sort: pagination.strings('sort'),
              defaultSort: pagination.optionalString('defaultSort'),
            ),
      requestBody: body == null
          ? null
          : RequestBodyModel(
              required: body.boolean('required'),
              content: [
                for (final item in body.objects('content'))
                  BodyContent(
                    mediaType: item.string('mediaType'),
                    type: TypeNode.read(item.object('type')),
                    encoding: _encoding(item),
                  ),
              ],
            ),
      success: parsed,
      successResponses: responses,
      errors: [
        for (final item in reader.optionalObjects('errors'))
          ErrorStatus(
            status: item.integer('status'),
            metadata: switch (item.optionalObject('metadata')) {
              final metadata? => DeclaredMetadata(
                required: metadata.boolean('required'),
                type: TypeNode.read(metadata.object('type')),
              ),
              null => null,
            },
          ),
      ],
      tasks: reader.optionalStrings('tasks'),
      summary: reader.optionalString('summary'),
      description: reader.optionalString('description'),
      deprecated: reader.optionalBool('deprecated') ?? false,
      site: reader.path,
    );
  }

  /// The `operationId`, which is the printed method's name.
  final String operationId;

  /// The HTTP method, upper case.
  final String method;

  /// The path template.
  final String path;

  /// The unit of a client it belongs to, which the model states.
  final Unit unit;

  /// The `x-sdk-namespace`, `<group>.<resource>`.
  final String? namespace;

  /// The publishable-key scope it names.
  final String? scope;

  /// Whether the operation may be repeated after a failure no request was answered by, its
  /// `x-idempotent`.
  final bool idempotent;

  /// The `x-timeout-ms`, which every operation but an event stream states.
  final int? timeoutMs;

  /// Whether it declares an `Idempotency-Key` header.
  final bool idempotencyKey;

  /// Whether it declares an `If-Match` header.
  final bool conditional;

  /// Whether it answers a conditional read with a 304.
  final bool notModified;

  /// The six credential facts.
  final Credentials credentials;

  /// The parameters its path template names, in the template's order.
  final List<Parameter> pathParameters;

  /// Its query parameters, in the operation's order.
  final List<Parameter> queryParameters;

  /// The headers a caller sets.
  final List<Parameter> headerParameters;

  /// Its pagination, on an operation that pages by cursor.
  final Pagination? pagination;

  /// The body a request sends, or `null` where the operation takes none.
  final RequestBodyModel? requestBody;

  /// How it answers on success.
  final Success success;

  /// The statuses its success answers with, each with the headers it declares.
  final List<SuccessResponse> successResponses;

  /// The error statuses it declares.
  final List<ErrorStatus> errors;

  /// The tasks a write triggers.
  final List<String> tasks;

  /// The contract's one-line summary of the operation, which opens its doc comment.
  final String? summary;

  /// The contract's prose about the operation, printed as its doc comment.
  final String? description;

  /// Whether the contract deprecates it.
  final bool deprecated;

  /// Where it sits, for refusals.
  final String site;
}

/// The six credential facts an operation declares, a REST, Tile or Data API operation alike.
final class Credentials {
  /// The facts as the model states them.
  const Credentials({
    required this.actingUser,
    required this.acceptsShareToken,
    required this.requiresSession,
    required this.requiresSecretKey,
    required this.takesNoCredential,
    required this.pendingInvitee,
  });

  /// Reads the facts, refusing an acting user this printer does not know.
  factory Credentials.read(JsonReader reader) {
    final actingUser = reader.string('actingUser');
    if (!const {'required', 'optional', 'none'}.contains(actingUser)) {
      throw reader.refuse(
        'an acting user `$actingUser`, which this printer does not know',
      );
    }
    return Credentials(
      actingUser: actingUser,
      acceptsShareToken: reader.boolean('acceptsShareToken'),
      requiresSession: reader.boolean('requiresSession'),
      requiresSecretKey: reader.boolean('requiresSecretKey'),
      takesNoCredential: reader.boolean('takesNoCredential'),
      pendingInvitee: reader.boolean('pendingInvitee'),
    );
  }

  /// `required`, `optional` or `none`.
  final String actingUser;

  /// Whether a share token authenticates the operation.
  final bool acceptsShareToken;

  /// Whether every requirement names a session token.
  final bool requiresSession;

  /// Whether only a secret key authenticates the operation.
  final bool requiresSecretKey;

  /// Whether the operation takes no credential.
  final bool takesNoCredential;

  /// Whether an invitee not yet a member is answered as a member is.
  final bool pendingInvitee;
}

/// One parameter of an operation.
final class Parameter {
  /// A parameter as the model states it.
  const Parameter({
    required this.name,
    required this.required,
    required this.type,
    this.description,
    this.deprecated = false,
    this.hasDefault = false,
  });

  /// Reads a parameter; a path parameter is always required.
  factory Parameter.read(JsonReader reader, {bool alwaysRequired = false}) =>
      Parameter(
        name: reader.string('name'),
        required: alwaysRequired || (reader.optionalBool('required') ?? false),
        type: TypeNode.read(reader.object('type')),
        description: reader.optionalString('description'),
        deprecated: reader.optionalBool('deprecated') ?? false,
        hasDefault: reader.has('default'),
      );

  /// Its name, as the wire spells it.
  final String name;

  /// Whether the caller must send it.
  final bool required;

  /// The type the parameter's value takes, as the model describes it.
  final TypeNode type;

  /// The contract's prose about the parameter, printed as its doc comment.
  final String? description;

  /// Whether the contract deprecates it.
  final bool deprecated;

  /// Whether the bundle states a default, which the server applies.
  final bool hasDefault;
}

/// What an operation that pages by cursor declares.
final class Pagination {
  /// The facts as the model states them.
  const Pagination({required this.sort, this.defaultSort});

  /// The orders its `sort` takes.
  final List<String> sort;

  /// The order it sorts by where the caller names none.
  final String? defaultSort;
}

/// An operation's request body.
final class RequestBodyModel {
  /// A body as the model states it.
  const RequestBodyModel({required this.required, required this.content});

  /// Whether the caller must send it.
  final bool required;

  /// Each media type it is taken in, in the contract's order.
  final List<BodyContent> content;
}

/// One media type a body is taken in.
final class BodyContent {
  /// A media type as the model states it.
  const BodyContent({
    required this.mediaType,
    required this.type,
    this.encoding = const {},
  });

  /// The media type the body is sent as, `application/json`.
  final String mediaType;

  /// The body's type in it.
  final TypeNode type;

  /// The media type each part of a form carries where its caller names none, by the part's
  /// property, as the model's `encoding` states it; empty where it states none.
  final Map<String, String> encoding;
}

/// The `encoding` of the body content [content] reads, each part's `contentType` by its `property`,
/// refusing a part named twice and an entry that states anything else.
///
/// An encoding is the one place the reader refuses a key it is not asked for: what it states
/// changes the bytes a part is sent as, so one this printer would pass over is a part sent wrongly,
/// never a key read forward.
Map<String, String> _encoding(JsonReader content) {
  final encoding = <String, String>{};
  for (final entry in content.optionalObjects('encoding')) {
    for (final key in entry.json.keys) {
      if (key != 'property' && key != 'contentType') {
        throw entry.refuse(
          'an encoding states `$key`, which no form part is printed with',
          key,
        );
      }
    }
    final property = entry.string('property');
    if (encoding.containsKey(property)) {
      throw entry.refuse('the part `$property` encoded twice', 'property');
    }
    encoding[property] = entry.string('contentType');
  }
  return encoding;
}

/// How an operation answers on success.
sealed class Success {
  const Success();
}

/// The JSON envelope, with `data` and `metadata` where the operation narrows them.
final class EnvelopeSuccess extends Success {
  /// An envelope as the model states it.
  const EnvelopeSuccess({this.data, this.metadata});

  /// The type at `data`.
  final TypeNode? data;

  /// The type at `extensions.metadata`.
  final DeclaredMetadata? metadata;
}

/// A Server-Sent Events stream, each record's `data` an [event].
final class EventStreamSuccess extends Success {
  /// A stream as the model states it.
  const EventStreamSuccess({required this.event});

  /// The type of each record's `data`.
  final TypeNode event;
}

/// Bytes, in one of [mediaTypes].
final class BinarySuccess extends Success {
  /// A binary success as the model states it.
  const BinarySuccess({required this.mediaTypes, this.documents = const []});

  /// The media types the server chooses among.
  final List<String> mediaTypes;

  /// The JSON documents a template's route answers, each with its type.
  final List<({String mediaType, TypeNode type})> documents;
}

/// Metadata an envelope or an error status declares.
final class DeclaredMetadata {
  /// Metadata as the model states it.
  const DeclaredMetadata({required this.required, required this.type});

  /// Whether it is always present.
  final bool required;

  /// The type the metadata takes, as the model describes it.
  final TypeNode type;
}

/// One status a success answers with.
final class SuccessResponse {
  /// A status as the model states it.
  const SuccessResponse({required this.status, required this.headers});

  /// Reads every status [success] answers with, refusing a success that names none.
  static List<SuccessResponse> readAll(JsonReader success) {
    final responses = [
      for (final item in success.objects('responses'))
        SuccessResponse(
          status: item.integer('status'),
          headers: [
            for (final header in item.optionalObjects('headers'))
              Header(
                name: header.string('name'),
                required: header.boolean('required'),
                type: TypeNode.read(header.object('type')),
                description: header.optionalString('description'),
              ),
          ],
        ),
    ];
    if (responses.isEmpty) {
      throw success.refuse('a success that names no status');
    }
    return responses;
  }

  /// The HTTP status the success is answered with, in the 2xx range.
  final int status;

  /// The headers it declares.
  final List<Header> headers;
}

/// One header a success declares.
final class Header {
  /// A header as the model states it.
  const Header({
    required this.name,
    required this.required,
    required this.type,
    this.description,
  });

  /// The header's name, as the wire spells it.
  final String name;

  /// Whether it is always sent.
  final bool required;

  /// The type the header's value takes, as the model describes it.
  final TypeNode type;

  /// The contract's prose about the header, printed as its doc comment.
  final String? description;
}

/// One error status an operation declares.
final class ErrorStatus {
  /// A status as the model states it.
  const ErrorStatus({required this.status, this.metadata});

  /// The HTTP status the error is answered with, `404`.
  final int status;

  /// The metadata the status adds.
  final DeclaredMetadata? metadata;
}
