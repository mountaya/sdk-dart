import '../model/operation.dart';
import '../model/printer_error.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'member.dart';
import 'object_printer.dart';
import 'printed_files.dart';
import 'shape.dart';
import 'space.dart';
import 'surface_printer.dart';

/// One printed accessor class: its name, its file, and what it is.
typedef Accessor = ({String name, String path, String doc});

/// One printed operation's declaration constant and the file it is in.
typedef Declared = ({String constant, String path});

/// The name of the method that walks the listing [operationId] answers a page of: the operation's
/// name, verbatim, after `walk`, so `getItineraries` is walked by `walkGetItineraries`.
String walkName(String operationId) =>
    'walk${DartText.upperFirst(operationId)}';

/// The name of the function that builds the accessor [accessor] over a transport, which the file
/// declaring it publishes nowhere: the accessor's own constructor is private, so no public
/// signature names the transport's seam (SPEC.md section 3).
String accessorFactoryName(String accessor) =>
    '${DartText.lowerFirst(accessor)}Of';

/// Prints [accessor]'s private constructor, the field holding the transport, and the function
/// that builds it over a transport, which the accessor's group or the surface calls.
void printAccessorHead(
  DartFile file,
  ({String name, String path, String doc}) accessor,
  String constructorDoc,
) {
  final w = file.writer;
  final caller = file.seam(Seam.caller, 'OperationCaller');
  w.doc(constructorDoc);
  w.line('const ${accessor.name}._(this._caller);');
  w.line();
  w.line('final $caller _caller;');
}

/// Prints the function that builds [accessor] over a transport, after its class.
void printAccessorFactory(
  DartFile file,
  ({String name, String path, String doc}) accessor,
) {
  final w = file.writer;
  final caller = file.seam(Seam.caller, 'OperationCaller');
  w.line();
  w.doc(
    'Returns the accessor `${accessor.name}` over [caller], the transport every one of its '
    'operations is called through.',
  );
  w.signature('${accessor.name} ${accessorFactoryName(accessor.name)}', [
    '$caller caller',
  ], body: Atom('${accessor.name}._(caller)'));
}

/// The printer of every REST and Tile API operation: an `OperationDeclaration` constant stating
/// every fact of the model, a method on the accessor class its `x-sdk-namespace` names, and the
/// query and body types the method takes (SPEC.md section 3).
///
/// An operation that pages by cursor gets a second method beside it, its walk, which answers the
/// listing's rows one at a time.
final class OperationPrinter {
  /// A printer of [rest] and [tiles] into [files].
  OperationPrinter(this.files, {required this.rest, required this.tiles});

  /// Where the files go.
  final PrintedFiles files;

  /// The REST surface's printer.
  final SurfacePrinter rest;

  /// The Tile API surface's printer.
  final SurfacePrinter tiles;

  /// The groups each unit hangs on the client, by getter name: the core's, which
  /// `GeneratedSurface` holds a getter for, and the admin unit's, which its extension declares.
  final Map<Unit, Map<String, Accessor>> groups = {
    for (final unit in Unit.values) unit: {},
  };

  /// Every accessor class each unit prints.
  final Map<Unit, List<Accessor>> accessors = {
    for (final unit in Unit.values) unit: [],
  };

  /// Every REST operation's declaration, in the model's order once every one of its unit is
  /// printed, by unit.
  final Map<Unit, List<Declared>> restDeclarations = {
    for (final unit in Unit.values) unit: [],
  };

  /// Every Tile API operation's declaration, in the model's order: the core's alone.
  final List<Declared> tileDeclarations = [];

  /// The names a method declares of its own, or a walk reads as a default, which no path parameter
  /// may take.
  static const Set<String> reservedParameters = {
    'body',
    'idempotencyKey',
    'ifMatch',
    'options',
    'query',
    'input',
    'select',
    'pageSize',
    'maxPages',
  };

  /// The names the accessor files import without a prefix, which no accessor may take.
  static const Set<String> seamNames = {
    'ActingUser',
    'BinaryResponse',
    'CredentialDeclaration',
    'DataOperation',
    'EventStream',
    'JsonBody',
    'MultipartBody',
    'MultipartFile',
    'OperationCaller',
    'OperationDeclaration',
    'PagedQuery',
    'PageWalk',
    'PaginationDeclaration',
    'RequestBody',
    'RequestOptions',
    'Response',
    'SuccessKind',
    'Surface',
  };

  /// Prints every operation of [unit], [restOperations] of the REST surface and [tileOperations]
  /// of the Tile API, which holds nothing of the admin unit.
  void printAll(
    Unit unit,
    List<Operation> restOperations,
    List<Operation> tileOperations,
  ) {
    final byGroup = <String, Map<String, List<Operation>>>{};
    for (final operation in [...restOperations, ...tileOperations]) {
      if (operation.unit != unit) {
        throw StateError(
          '${operation.site}: an operation of the ${operation.unit.name} unit printed with the '
          '${unit.name} unit',
        );
      }
    }
    for (final operation in restOperations) {
      final namespace = operation.namespace;
      if (namespace == null) {
        throw PrinterError('${operation.site}: no `x-sdk-namespace`');
      }
      final segments = namespace.split('.');
      if (segments.length != 2 || !segments.every(DartText.isMemberName)) {
        throw PrinterError(
          '${operation.site}: a namespace `$namespace` that is not `group.resource`',
        );
      }
      byGroup
          .putIfAbsent(segments[0], () => {})
          .putIfAbsent(segments[1], () => [])
          .add(operation);
    }
    for (final group in byGroup.keys.toList()..sort()) {
      final resources = byGroup[group] ?? const {};
      final groupClass = _accessorName(DartText.upperFirst(group));
      final resourceClasses = <String, Accessor>{};
      for (final resource in resources.keys.toList()..sort()) {
        final name = _accessorName(
          '$groupClass${DartText.upperFirst(resource)}',
        );
        final accessor = (
          name: name,
          path: unit.at(
            'lib/src/generated/accessors/${DartText.snakeCase(name)}.dart',
          ),
          doc:
              'The `$group.$resource` operations of ${rest.space.title}, one method to an '
              'operation.',
        );
        _printAccessor(
          unit,
          accessor,
          resources[resource] ?? const [],
          rest,
          restDeclarations[unit] ?? [],
        );
        resourceClasses[resource] = accessor;
      }
      final accessor = (
        name: groupClass,
        path: unit.at(
          'lib/src/generated/accessors/${DartText.snakeCase(groupClass)}.dart',
        ),
        doc:
            'The `$group` operations of ${rest.space.title}, one getter to a resource.',
      );
      _printGroup(unit, accessor, group, resourceClasses);
      groups[unit]?[group] = accessor;
    }
    for (final operation in tileOperations) {
      if (operation.namespace != null) {
        throw PrinterError(
          '${operation.site}: a namespace on the Tile API, which is un-namespaced',
        );
      }
    }
    if (unit == Unit.core) {
      final tilesAccessor = (
        name: _accessorName('Tiles'),
        path: unit.at('lib/src/generated/accessors/tiles.dart'),
        doc:
            'The operations of ${tiles.space.title} a caller awaits, one method to an operation. '
            'The tile routes themselves are URL templates a map fetches, and no method here binds '
            'one.',
      );
      _printAccessor(
        unit,
        tilesAccessor,
        tileOperations,
        tiles,
        tileDeclarations,
      );
      groups[unit]?['tiles'] = tilesAccessor;
    }
    final order = {
      for (var i = 0; i < restOperations.length; i++)
        '${restOperations[i].operationId}Declaration': i,
    };
    restDeclarations[unit]?.sort(
      (a, b) => (order[a.constant] ?? 0).compareTo(order[b.constant] ?? 0),
    );
  }

  final Set<String> _accessorNames = {};

  String _accessorName(String name) {
    if (!DartText.isTypeName(name) ||
        seamNames.contains(name) ||
        !_accessorNames.add(name)) {
      throw PrinterError(
        'the accessor `$name` is no name the printer can take',
      );
    }
    return name;
  }

  void _printGroup(
    Unit unit,
    Accessor accessor,
    String group,
    Map<String, Accessor> resources,
  ) {
    final file = files.open(accessor.path);
    final w = file.writer;
    w.doc(accessor.doc);
    w.block('final class ${accessor.name} {', () {
      printAccessorHead(
        file,
        accessor,
        'The `$group` operations, each called through the transport handed in.',
      );
      for (final MapEntry(key: resource, value: target) in resources.entries) {
        final factory = accessorFactoryName(target.name);
        file.import(target.path, names: [target.name, factory]);
        w.line();
        w.doc('The `$group.$resource` operations.');
        w.line('${target.name} get $resource => $factory(_caller);');
      }
    });
    printAccessorFactory(file, accessor);
    files.emit(file);
    accessors[unit]?.add(accessor);
  }

  void _printAccessor(
    Unit unit,
    Accessor accessor,
    List<Operation> operations,
    SurfacePrinter surface,
    List<Declared> declared,
  ) {
    final file = files.open(accessor.path);
    final w = file.writer;
    final constants = <String>[];
    for (final operation in operations) {
      constants.add(_declaration(file, operation, surface.space));
      declared.add((constant: constants.last, path: accessor.path));
      w.line();
    }
    w.doc(accessor.doc);
    w.block('final class ${accessor.name} {', () {
      printAccessorHead(
        file,
        accessor,
        'The operations, each called through the transport handed in.',
      );
      final methods = <String>{};
      for (var i = 0; i < operations.length; i++) {
        final operation = operations[i];
        for (final name in [
          operation.operationId,
          if (operation.pagination != null) walkName(operation.operationId),
        ]) {
          if (!DartText.isMemberName(name) || !methods.add(name)) {
            throw PrinterError('${operation.site}: `$name` is no method name');
          }
        }
        w.line();
        _method(file, operation, surface, constants[i]);
      }
    });
    printAccessorFactory(file, accessor);
    files.emit(file);
    accessors[unit]?.add(accessor);
  }

  String _declaration(DartFile file, Operation operation, Space space) {
    final w = file.writer;
    final c = file.core;
    final constant = '${operation.operationId}Declaration';
    final declaration = file.seam(Seam.declaration, 'OperationDeclaration');
    String seam(String name) => file.seam(Seam.declaration, name);
    final credentials = operation.credentials;
    final success = switch (operation.success) {
      EnvelopeSuccess() => 'envelope',
      EventStreamSuccess() => 'eventStream',
      BinarySuccess() => 'binary',
    };
    final pagination = operation.pagination;
    final timeout = operation.timeoutMs;
    _checkDeclaredTypes(operation, space);
    w.doc(
      'The facts of `${operation.operationId}` the transport reads at request time, as '
      '`sdk/model.json` states them.',
    );
    w.assignment(
      'const $declaration $constant',
      Call(declaration, [
        Named('surface', Atom('${seam('Surface')}.${space.key}')),
        Named('operationId', Atom(DartText.literal(operation.operationId))),
        Named('method', Atom(DartText.literal(operation.method))),
        Named('path', Atom(DartText.literal(operation.path))),
        Named('idempotent', Atom('${operation.idempotent}')),
        if (timeout != null)
          Named(
            'timeout',
            Call(c('Duration'), [Named('milliseconds', Atom('$timeout'))]),
          ),
        Named('credentials', credentialsCode(file, credentials)),
        Named('declaresIdempotencyKey', Atom('${operation.idempotencyKey}')),
        Named('isConditional', Atom('${operation.conditional}')),
        if (pagination != null)
          Named(
            'pagination',
            Call(seam('PaginationDeclaration'), [
              Named(
                'sort',
                Collection.list([
                  for (final sort in pagination.sort)
                    Atom(DartText.literal(sort)),
                ]),
              ),
              if (pagination.defaultSort case final sort?)
                Named('defaultSort', Atom(DartText.literal(sort))),
            ]),
          ),
        Named('success', Atom('${seam('SuccessKind')}.$success')),
        Named(
          'successStatuses',
          successStatusesCode(operation.successResponses),
        ),
        Named(
          'errorStatuses',
          Collection.list([
            for (final error in operation.errors) Atom('${error.status}'),
          ]),
        ),
        Named(
          'tasks',
          Collection.list([
            for (final task in operation.tasks) Atom(DartText.literal(task)),
          ]),
        ),
        Named('successHeaders', successHeadersCode(operation.successResponses)),
      ]),
    );
    return constant;
  }

  /// Resolves every type an operation declares that no method prints, so a name that names no
  /// component is refused rather than read past: the headers a success declares, the metadata an
  /// error status adds, and the documents a template's route answers.
  void _checkDeclaredTypes(Operation operation, Space space) {
    for (final response in operation.successResponses) {
      for (final header in response.headers) {
        resolves(header.type, space, operation.site);
      }
    }
    for (final error in operation.errors) {
      if (error.metadata case final metadata?) {
        resolves(metadata.type, space, operation.site);
      }
    }
    if (operation.success case BinarySuccess(:final documents)) {
      for (final document in documents) {
        resolves(document.type, space, operation.site);
      }
    }
  }

  void _method(
    DartFile file,
    Operation operation,
    SurfacePrinter surface,
    String constant,
  ) {
    final space = surface.space;
    final shapes = SurfaceShapes(space, file);
    final w = file.writer;
    final c = file.core;
    final site = operation.site;
    if (operation.headerParameters.isNotEmpty) {
      throw PrinterError(
        '$site: the caller\'s own headers ${operation.headerParameters.map((h) => h.name)}, which the '
        'transport\'s seam carries none of',
      );
    }
    final parameters = <String>[];
    final arguments = <Code>[];
    final path = <Code>[];
    for (final parameter in _pathParameters(operation)) {
      final shape = shapes.of(parameter.type, usage: const ['request']);
      final text = shape.text;
      if (text == null || shapes.nullable(parameter.type)) {
        throw PrinterError(
          '$site: the path parameter `${parameter.name}` has no path spelling',
        );
      }
      parameters.add('required ${shape.type} ${parameter.name}');
      path.add(
        Named(DartText.literal(parameter.name), Atom(text(parameter.name))),
      );
    }
    if (operation.queryParameters.isNotEmpty) {
      final name = _printQuery(operation, surface);
      final type = shapes.refer(name);
      final required = operation.queryParameters.any(
        (parameter) => parameter.required,
      );
      parameters.add(
        required ? 'required $type query' : '$type query = const $type()',
      );
    }
    final listing = [...parameters];
    final body = _bodyParameter(operation, surface, shapes);
    if (body != null) {
      final required = operation.requestBody?.required ?? false;
      parameters.add(
        required ? 'required ${body.type} body' : '${body.type}? body',
      );
      if (operation.success is EventStreamSuccess) {
        throw PrinterError(
          '$site: an event stream that takes a body, which the seam opens none with',
        );
      }
    }
    if (operation.idempotencyKey) {
      parameters.add('${c('String')}? idempotencyKey');
    }
    if (operation.conditional) parameters.add('${c('String')}? ifMatch');
    parameters.add('${file.seam(Seam.options, 'RequestOptions')}? options');

    final doc = StringBuffer(
      [
        operation.summary,
        operation.description,
      ].whereType<String>().join('\n\n'),
    );
    if (doc.isEmpty) doc.write("The contract's `${operation.operationId}`.");
    if (operation.idempotencyKey) {
      doc.write(
        '\n\n`idempotencyKey` is the `Idempotency-Key` every attempt of the call '
        'sends: the caller\'s own, which makes two of its calls one write, or one '
        'the client draws once.',
      );
    }
    if (operation.conditional) {
      doc.write(
        "\n\n`ifMatch` is the `etag` the caller read the resource under, or `'*'`, "
        'sent as `If-Match` exactly as given on every attempt, and nothing is sent '
        'where it is `null`.',
      );
    }
    doc.write(
      '\n\n`options` overrides what one call may of the client\'s configuration.',
    );
    w.doc(doc.toString());
    if (operation.deprecated) {
      w.line(
        '@${c('Deprecated')}(${DartText.literal(DartText.firstSentence(operation.summary ?? operation.description))})',
      );
    }

    String? returns;
    final callArguments = <Code>[Atom(constant)];
    switch (operation.success) {
      case EnvelopeSuccess(:final data, :final metadata):
        final response = file.seam(Seam.response, 'Response');
        Shape dataShape;
        var dataNullable = false;
        if (data == null || data is NullNode || data is AnyNode) {
          dataShape = open(file);
        } else {
          dataShape = shapes.of(data, usage: const ['response']);
          dataNullable = shapes.nullable(data);
        }
        String metadataType;
        Code metadataReader;
        if (metadata == null) {
          metadataType = '${c('Map')}<${c('String')}, ${c('Object')}?>?';
          metadataReader = Atom(file.wire('openMapOrNull'));
        } else {
          final shape = shapes.of(metadata.type, usage: const ['response']);
          final nullable = !metadata.required || shapes.nullable(metadata.type);
          metadataType = shape.spelled(nullable: nullable);
          metadataReader = nullable ? shape.nullableReader(file) : shape.reader;
        }
        returns =
            '${c('Future')}<$response<${dataShape.spelled(nullable: dataNullable)}, $metadataType>>';
        callArguments
          ..add(
            Named(
              'decodeData',
              dataNullable ? dataShape.nullableReader(file) : dataShape.reader,
            ),
          )
          ..add(Named('decodeMetadata', metadataReader));
      case EventStreamSuccess(:final event):
        final shape = shapes.of(event, usage: const ['response']);
        final nullable = shapes.nullable(event);
        returns =
            '${file.seam(Seam.events, 'EventStream')}<${shape.spelled(nullable: nullable)}>';
        callArguments.add(
          Named(
            'decodeEvent',
            nullable ? shape.nullableReader(file) : shape.reader,
          ),
        );
      case BinarySuccess():
        returns = '${c('Future')}<${file.seam(Seam.binary, 'BinaryResponse')}>';
    }
    if (path.isNotEmpty) {
      arguments.add(Named('pathParameters', Collection.braces(path)));
    }
    if (operation.queryParameters.isNotEmpty) {
      arguments.add(const Named('query', Atom('query.toJson()')));
    }
    if (body != null) {
      final required = operation.requestBody?.required ?? false;
      final payload = body.payload.flat;
      arguments.add(
        Named(
          'body',
          required
              ? body.payload
              : Atom(
                  payload.startsWith('body.')
                      ? 'body?.${payload.substring(5)}'
                      : 'body == null ? null : $payload',
                ),
        ),
      );
    }
    if (operation.idempotencyKey) {
      arguments.add(const Named('idempotencyKey', Atom('idempotencyKey')));
    }
    if (operation.conditional) {
      arguments.add(const Named('ifMatch', Atom('ifMatch')));
    }
    arguments.add(const Named('options', Atom('options')));
    final callee = switch (operation.success) {
      EnvelopeSuccess() => '_caller.call',
      EventStreamSuccess() => '_caller.events',
      BinarySuccess() => '_caller.binary',
    };
    // A method answering a future encodes what it was handed inside it, so a value its own
    // `toJson` refuses, a `Uri` with no scheme among them, reaches the caller through the future
    // rather than out of the call.
    w.signature(
      '$returns ${operation.operationId}',
      parameters,
      named: true,
      body: Call(callee, [...callArguments, ...arguments]),
      isAsync: operation.success is! EventStreamSuccess,
    );
    if (operation.pagination != null) {
      w.line();
      _walk(file, operation, shapes, constant, listing: listing, path: path);
    }
  }

  /// Prints the walk of a listing paged by cursor beside its page method: the page method's path
  /// parameters and query, a page size and a ceiling on requests, answered as a `Stream` of the
  /// listing's rows through the transport's one walk (`transport.pagination.walk`).
  void _walk(
    DartFile file,
    Operation operation,
    SurfaceShapes shapes,
    String constant, {
    required List<String> listing,
    required List<Code> path,
  }) {
    final w = file.writer;
    final c = file.core;
    final site = operation.site;
    final rows = switch (operation.success) {
      EnvelopeSuccess(:final data?) when !shapes.nullable(data) => _rowsOf(
        data,
        shapes.space,
      ),
      _ => null,
    };
    if (rows == null) {
      throw PrinterError(
        '$site: it pages by cursor and answers no list of rows, which no walk reads',
      );
    }
    if (operation.requestBody?.content.isNotEmpty ?? false) {
      throw PrinterError(
        '$site: it pages by cursor and takes a body, which no walk sends',
      );
    }
    final row = shapes.of(rows, usage: const ['response']);
    final nullable = shapes.nullable(rows);
    final id = operation.operationId;
    w.doc(
      'Walks the listing `$id` answers, one row at a time, requesting a page only once the rows '
      'before it were handed on (`transport.pagination.walk`).\n\n'
      'Every request sends `query`, its filters and `sort` included, with its `limit` replaced '
      'by `pageSize`, from 1 to 100, and its `cursor` by the one the walk has reached, starting '
      "from `query`'s own, so a walk resumes where an earlier one stopped. It follows every page "
      'for as long as a `next_cursor` names one, an empty page included, and stops at a null '
      '`next_cursor`, at `maxPages` requests, which raises nothing, or at a cursor it has '
      'already sent, which raises the base `ApiException`. A `pageSize` or a `maxPages` out of '
      'its range is a `ConfigurationException` before any request, and a cancelled subscription '
      'requests no further page.\n\n'
      '`options` overrides what every request of the walk may of the client\'s configuration, '
      'and its signal, once aborted, ends the walk with its reason.',
    );
    if (operation.deprecated) {
      w.line(
        '@${c('Deprecated')}(${DartText.literal(DartText.firstSentence(operation.summary ?? operation.description))})',
      );
    }
    w.signature(
      '${c('Stream')}<${row.spelled(nullable: nullable)}> ${walkName(id)}',
      [
        ...listing,
        '${c('int')} pageSize = ${file.seam(Seam.pagination, 'PageWalk')}.defaultPageSize',
        '${c('int')}? maxPages',
        '${file.seam(Seam.options, 'RequestOptions')}? options',
      ],
      named: true,
      body: Call('_caller.walk', [
        Atom(constant),
        Named('decodeRow', nullable ? row.nullableReader(file) : row.reader),
        if (path.isNotEmpty) Named('pathParameters', Collection.braces(path)),
        if (operation.queryParameters.isNotEmpty)
          const Named('query', Atom('query.toJson()')),
        const Named('pageSize', Atom('pageSize')),
        const Named('maxPages', Atom('maxPages')),
        const Named('options', Atom('options')),
      ]),
    );
  }

  /// The type of one row of [data], a list or an alias of one, or `null` where it is neither.
  TypeNode? _rowsOf(TypeNode data, Space space) => switch (data) {
    ArrayNode(:final items) => items,
    RefNode(:final name) => switch (space.schemas[name]) {
      AliasSchema(:final type) => _rowsOf(type, space),
      _ => null,
    },
    _ => null,
  };

  List<Parameter> _pathParameters(Operation operation) {
    final placed = <(int, Parameter)>[];
    final names = <String>{};
    for (final parameter in operation.pathParameters) {
      if (!DartText.isMemberName(parameter.name) ||
          reservedParameters.contains(parameter.name) ||
          Prefixed.names.contains(parameter.name) ||
          !names.add(parameter.name)) {
        throw PrinterError(
          '${operation.site}: a path parameter named `${parameter.name}`, which the method cannot take',
        );
      }
      final at = operation.path.indexOf('{${parameter.name}}');
      if (at < 0) {
        throw PrinterError(
          '${operation.site}: `${parameter.name}` is not in the path `${operation.path}`',
        );
      }
      placed.add((at, parameter));
    }
    final holes = RegExp(r'\{([^}]*)\}')
        .allMatches(operation.path)
        .map((match) => match.group(1));
    for (final hole in holes) {
      if (hole == null || !names.contains(hole)) {
        throw PrinterError(
          '${operation.site}: `{$hole}` in the path names no path parameter',
        );
      }
    }
    placed.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, parameter) in placed) parameter];
  }

  /// Whether [node], through every alias, is a scalar other than bytes, or a list of them where it
  /// is not [listed] already: the shapes a query carries, as both native printers read it, which
  /// refuse every object, a map of free-form keys and a value of no declared type included.
  bool _isScalarOrScalars(TypeNode node, Space space, {bool listed = false}) =>
      switch (node) {
        ScalarNode(:final format) => format != 'binary',
        ArrayNode(:final items) =>
          !listed && _isScalarOrScalars(items, space, listed: true),
        RefNode(:final name) => switch (space.schemas[name]) {
          EnumSchema() => true,
          AliasSchema(:final type) => _isScalarOrScalars(
            type,
            space,
            listed: listed,
          ),
          _ => false,
        },
        MapNode() ||
        InlineObjectNode() ||
        InlineUnionNode() ||
        NullNode() ||
        AnyNode() => false,
      };

  String _printQuery(Operation operation, SurfacePrinter surface) {
    final space = surface.space;
    final name = '${DartText.upperFirst(operation.operationId)}Query';
    space.synthesize(name, operation.site, operation.unit);
    final file = files.open(space.fileOf(name));
    final shapes = SurfaceShapes(space, file);
    final pagination = operation.pagination;
    final members = <Member>[];
    for (final parameter in operation.queryParameters) {
      final shape = shapes.of(parameter.type, usage: const ['request']);
      final nullable = shapes.nullable(parameter.type);
      final paged =
          pagination != null &&
          (parameter.name == 'cursor' || parameter.name == 'limit');
      // A scalar has a text of its own, and a list of plain scalars is written one pair per item,
      // OpenAPI's default. A map of free-form keys, a value of no declared type and a list of
      // either is its own wire JSON too, and has no text a query carries.
      if (shape.text == null &&
          !(shape.writer.identity &&
              _isScalarOrScalars(parameter.type, space))) {
        throw PrinterError(
          '${operation.site}: the query parameter `${parameter.name}` has no query spelling',
        );
      }
      final doc = StringBuffer(
        parameter.description ?? "The contract's `${parameter.name}`.",
      );
      if (parameter.hasDefault && !parameter.required) {
        doc.write(
          '\n\nLeft out, the server applies the default the contract states.',
        );
      }
      members.add(
        Member(
          name: parameter.name,
          shape: shape,
          presence: parameter.required
              ? (nullable ? Presence.requiredNullable : Presence.required)
              : Presence.optional,
          doc: doc.toString(),
          deprecation: parameter.deprecated
              ? DartText.firstSentence(parameter.description)
              : null,
          overrides: paged,
        ),
      );
    }
    String? paged;
    if (pagination != null) {
      final cursor = members
          .where((member) => member.name == 'cursor')
          .firstOrNull;
      final limit = members
          .where((member) => member.name == 'limit')
          .firstOrNull;
      if (cursor == null ||
          limit == null ||
          cursor.presence != Presence.optional ||
          limit.presence != Presence.optional ||
          cursor.shape.type != file.core('String') ||
          limit.shape.type != file.core('int')) {
        throw PrinterError(
          '${operation.site}: it pages by cursor and takes no optional `cursor` and `limit`',
        );
      }
      paged = '${file.prefixed(Prefixed.transport, 'PagedQuery')}<$name>';
    }
    ObjectPrinter(file).print(
      name: name,
      doc:
          'The query of `${operation.operationId}`, one property to a parameter.',
      members: members,
      style: ObjectStyle.query,
      interfaces: [?paged],
      pagedQuery: paged,
    );
    files.emit(file);
    surface.printed[name] = 'query';
    return name;
  }

  ({String type, Code payload})? _bodyParameter(
    Operation operation,
    SurfacePrinter surface,
    SurfaceShapes shapes,
  ) {
    final body = operation.requestBody;
    if (body == null || body.content.isEmpty) return null;
    final space = surface.space;
    final file = shapes.file;
    if (body.content.length == 1) {
      final content = body.content.single;
      final type = _bodyContentType(content, operation, space, shapes);
      return switch (content.mediaType) {
        'application/json' => (
          type: type.type,
          payload: Call(file.seam(Seam.caller, 'JsonBody'), [
            writeValue(type, const Atom('body'), file, nullable: false),
          ]),
        ),
        'multipart/form-data' => (
          type: type.type,
          payload: const Atom('body.toMultipart()'),
        ),
        final other => throw PrinterError(
          '${operation.site}: a body as `$other`',
        ),
      };
    }
    final name = '${DartText.upperFirst(operation.operationId)}Body';
    space.synthesize(name, operation.site, operation.unit);
    final bodyFile = files.open(space.fileOf(name));
    final bodyShapes = SurfaceShapes(space, bodyFile);
    final cases = <({String label, Shape shape, String mediaType})>[];
    for (final content in body.content) {
      final label = switch (content.mediaType) {
        'application/json' => 'json',
        'multipart/form-data' => 'multipart',
        final other => throw PrinterError(
          '${operation.site}: a body as `$other`',
        ),
      };
      if (cases.any((item) => item.label == label)) {
        throw PrinterError(
          '${operation.site}: a body in `${content.mediaType}` twice',
        );
      }
      cases.add((
        label: label,
        shape: _bodyContentType(content, operation, space, bodyShapes),
        mediaType: content.mediaType,
      ));
    }
    _printBody(bodyFile, name, operation, cases);
    files.emit(bodyFile);
    surface.printed[name] = 'body';
    return (
      type: shapes.refer(name),
      payload: const Atom('body.toRequestBody()'),
    );
  }

  Shape _bodyContentType(
    BodyContent content,
    Operation operation,
    Space space,
    SurfaceShapes shapes,
  ) {
    if (content.mediaType == 'multipart/form-data') {
      final type = content.type;
      if (type is! InlineObjectNode) {
        throw PrinterError(
          '${operation.site}: a `multipart/form-data` body not written inline',
        );
      }
      space.register(
        InlineObjectType(
          type.object,
          usage: const ['request'],
          unit: operation.unit,
          isForm: true,
          partTypes: content.encoding,
        ),
      );
      final name = shapes.refer(type.object.name);
      return Shape(
        type: name,
        reader: Atom('$name.fromJson'),
        writer: const MethodWriter('toMultipart'),
      );
    }
    if (content.encoding.isNotEmpty) {
      throw PrinterError(
        '${operation.site}: an encoding on a body as `${content.mediaType}`, which has no parts',
      );
    }
    final shape = shapes.of(content.type, usage: const ['request']);
    if (shapes.nullable(content.type)) {
      throw PrinterError('${operation.site}: a body that may be null');
    }
    return shape;
  }

  void _printBody(
    DartFile file,
    String name,
    Operation operation,
    List<({String label, Shape shape, String mediaType})> cases,
  ) {
    final w = file.writer;
    final c = file.core;
    final requestBody = file.prefixed(Prefixed.transport, 'RequestBody');
    w.doc(
      'The body of `${operation.operationId}`, which the contract takes in more than '
      'one media type: one constructor to a media type, in the contract\'s order.',
    );
    w.block('final class $name {', () {
      for (final item in cases) {
        w.doc('The body sent as `${item.mediaType}`.');
        final others = [
          for (final other in cases)
            if (other != item) '${other.label} = null',
        ];
        final head = 'const $name.${item.label}';
        final parameter = '${item.shape.type} this.${item.label}';
        final initializers = ': ${others.join(', ')};';
        if (w.indent + '$head($parameter) $initializers'.length <=
            DartText.width) {
          w.line('$head($parameter) $initializers');
        } else if (w.indent + '$head($parameter)'.length <= DartText.width) {
          w.line('$head($parameter)');
          w.line('  $initializers');
        } else {
          w.line('$head(');
          w.line('  $parameter,');
          w.line(') $initializers');
        }
        w.line();
      }
      for (final item in cases) {
        w.doc('The body as `${item.mediaType}`, where it is sent so.');
        w.field('${item.shape.type}?', item.label);
        w.line();
      }
      w.doc('The body as the request carries it.');
      w.block('$requestBody toRequestBody() {', () {
        for (final item in cases) {
          final payload = item.label == 'json'
              ? Call(file.prefixed(Prefixed.transport, 'JsonBody'), [
                  writeValue(
                    item.shape,
                    const Atom('value'),
                    file,
                    nullable: false,
                  ),
                ])
              : const Atom('value.toMultipart()');
          w.block('if (${item.label} case final value?) {', () {
            w.statement(payload, lead: 'return ');
          });
        }
        w.line("throw ${c('StateError')}('a body in no media type');");
      });
      w.line();
      equality(file, name, [
        for (final item in cases) (name: item.label, deep: item.shape.deep),
      ]);
    });
  }
}

/// Refuses [node] where it names a component [space] does not hold, anywhere inside it; nothing
/// is printed for it and no inline type is registered.
void resolves(TypeNode node, Space space, String site) {
  switch (node) {
    case RefNode(:final name):
      if (!space.schemas.containsKey(name)) {
        throw PrinterError('$site: `$name` names no component');
      }
    case ArrayNode(:final items):
      resolves(items, space, site);
    case MapNode(:final values, :final keys):
      resolves(values, space, site);
      if (keys != null) resolves(keys, space, site);
    case InlineObjectNode(:final object):
      for (final property in object.properties) {
        resolves(property.type, space, site);
      }
    case InlineUnionNode(:final members):
      for (final member in members) {
        resolves(member, space, site);
      }
    case ScalarNode() || NullNode() || AnyNode():
      break;
  }
}

/// The `CredentialDeclaration` stating [credentials], as [file] spells it: a REST, Tile or Data
/// API operation's alike.
Code credentialsCode(DartFile file, Credentials credentials) {
  String seam(String name) => file.seam(Seam.declaration, name);
  return Call(seam('CredentialDeclaration'), [
    Named(
      'actingUser',
      Atom('${seam('ActingUser')}.${credentials.actingUser}'),
    ),
    Named('acceptsShareToken', Atom('${credentials.acceptsShareToken}')),
    Named('requiresSession', Atom('${credentials.requiresSession}')),
    Named('requiresSecretKey', Atom('${credentials.requiresSecretKey}')),
    Named('takesNoCredential', Atom('${credentials.takesNoCredential}')),
    Named('pendingInvitee', Atom('${credentials.pendingInvitee}')),
  ]);
}

/// The statuses [responses] answer with, in the model's order.
Code successStatusesCode(List<SuccessResponse> responses) => Collection.list([
  for (final response in responses) Atom('${response.status}'),
]);

/// The headers each of [responses] declares, by name in the model's order, keyed by its status.
Code successHeadersCode(List<SuccessResponse> responses) => Collection.braces([
  for (final response in responses)
    Named(
      '${response.status}',
      Collection.list([
        for (final header in response.headers)
          Atom(DartText.literal(header.name)),
      ]),
    ),
]);
