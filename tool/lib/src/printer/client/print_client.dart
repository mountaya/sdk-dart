import '../model/model.dart';
import '../model/operation.dart';
import '../model/printer_error.dart';
import '../model/unit.dart';
import 'dart_file.dart';
import 'data_operation_printer.dart';
import 'data_printer.dart';
import 'error_code_printer.dart';
import 'facts_printer.dart';
import 'library_printer.dart';
import 'operation_printer.dart';
import 'printed_files.dart';
import 'runtime_printer.dart';
import 'space.dart';
import 'stream_printer.dart';
import 'surface_printer.dart';
import 'template_printer.dart';
import 'webhook_printer.dart';

/// Prints the client's generated surface from [model], split by the unit the model states on
/// everything it prints: `mountaya_client`'s, the core, and `mountaya_admin`'s, the admin unit
/// (SPEC.md section 3).
///
/// Each file's text is keyed by its path from the directory the packages sit in,
/// `mountaya_client/lib/…` and `mountaya_admin/lib/…`, every byte final, with no formatter
/// between the printer and the file. [packageVersion] is the version `mountaya_client`'s pubspec
/// names, which every request names the SDK by, and [modelDigest] the digest of the files the
/// model was read from with the elements' tables, which every printed file's header names and
/// `modelDigest` declares (`sdk/SPEC.md` section 11).
///
/// The core is printed whole before the admin unit, so an inline type both reach is the core's,
/// and a file of the core never names a type of the unit. It refuses, with a [PrinterError],
/// whatever it cannot print as the model states it, and skips nothing.
Map<String, String> printClient(
  Model model, {
  required String packageVersion,
  required String modelDigest,
}) {
  _checkUnits(model);
  final files = PrintedFiles(model.contract, modelDigest: modelDigest);
  final restSpace = Space(
    key: 'rest',
    library: Prefixed.restSchema,
    adminLibrary: Prefixed.adminSchema,
    directory: 'rest',
    title: 'the Map Studio API',
    schemas: model.rest.schemas,
  );
  final tileSpace = Space(
    key: 'tiles',
    library: Prefixed.tileSchema,
    directory: 'tiles',
    title: 'the Tile API',
    schemas: model.tiles.schemas,
  );
  if (model.tiles.webhooks.isNotEmpty) {
    throw PrinterError(
      'tiles.webhooks: webhooks on a surface this printer prints none for',
    );
  }
  List<Operation> restOf(Unit unit) => [
    for (final operation in model.rest.operations)
      if (operation.unit == unit) operation,
  ];
  // Every event is received in one unit, which the webhook printer refuses otherwise.
  final received = model.rest.webhooks;
  final receivedIn = received.isEmpty ? null : received.first.unit;

  final rest = SurfacePrinter(restSpace, files);
  final tiles = SurfacePrinter(tileSpace, files);
  final webhooks = WebhookPrinter(rest, files);
  final operations = OperationPrinter(files, rest: rest, tiles: tiles);

  // The core, printed whole first.
  rest.printComponents(Unit.core);
  tiles.printComponents(Unit.core);
  if (receivedIn == Unit.core) webhooks.printAll(received);
  operations.printAll(Unit.core, restOf(Unit.core), model.tiles.operations);
  _checkTemplates(model.rest.templates, restSpace);
  _checkTemplates(model.tiles.templates, tileSpace);
  final templates = [
    printTemplates(files, restSpace, model.rest.templates),
    printTemplates(files, tileSpace, model.tiles.templates),
  ];
  rest.printInline();
  tiles.printInline();

  final dataSpace = DataSpace(model.data);
  final data = DataPrinter(dataSpace, files)..printAll();
  final dataOperations = DataOperationPrinter(dataSpace, files)..printAll();
  operations.groups[Unit.core]?['data'] = dataOperations.accessor;
  operations.accessors[Unit.core]?.add(dataOperations.accessor);
  printErrorCodes(files, model);

  // Then the admin unit, which reads the core and is never read by it.
  rest.printComponents(Unit.admin);
  if (receivedIn == Unit.admin) webhooks.printAll(received);
  operations.printAll(Unit.admin, restOf(Unit.admin), const []);
  rest.printInline();

  printRuntime(files);
  printStreams(files, [
    (operations: model.rest.operations, space: restSpace),
    (operations: model.tiles.operations, space: tileSpace),
  ]);
  printSchemaVersion(files);
  printPackageVersion(files, packageVersion);
  printGeneratedSurface(files, operations.groups[Unit.core] ?? const {});
  for (final unit in Unit.values) {
    printSurfaceLibrary(
      files,
      unit: unit,
      library: restSpace.libraryOfUnit(unit),
      title: restSpace.title,
      types: {
        for (final MapEntry(key: name, value: kind) in rest.printed.entries)
          if (kind != 'geojson' && restSpace.unitOf(name) == unit)
            name: restSpace.fileOf(name),
      },
    );
  }
  printSurfaceLibrary(
    files,
    unit: Unit.core,
    library: Prefixed.tileSchema,
    title: tileSpace.title,
    types: {
      for (final MapEntry(key: name, value: kind) in tiles.printed.entries)
        if (kind != 'geojson') name: tileSpace.fileOf(name),
    },
  );
  printSurfaceLibrary(
    files,
    unit: Unit.core,
    library: Prefixed.dataSchema,
    title: 'the Data API',
    types: {for (final name in data.printed.keys) name: dataSpace.fileOf(name)},
  );
  for (final unit in Unit.values) {
    printTopicLibrary(files, unit, {
      if (unit == Unit.core) ...{
        'schemaVersion': unit.at('lib/src/generated/schema_version.dart'),
        'modelDigest': unit.at('lib/src/generated/schema_version.dart'),
        'UrlTemplate': unit.at('lib/src/generated/url_template.dart'),
        apiErrorCode: apiErrorCodePath,
        for (final template in templates) ?template?.name: template?.path ?? '',
      },
      for (final accessor in operations.accessors[unit] ?? const <Accessor>[])
        accessor.name: accessor.path,
      if (webhooks.unit == unit) ...webhooks.printed,
    });
  }
  printFacts(
    files,
    unit: Unit.core,
    operations: operations,
    rest: rest,
    tiles: tiles,
    data: dataOperations,
    dataTypes: data,
    webhooks: webhooks,
  );
  printFacts(
    files,
    unit: Unit.admin,
    operations: operations,
    rest: rest,
    webhooks: webhooks,
  );
  return files.files;
}

/// Refuses what the model states that no split prints: a group whose operations span both units,
/// and anything of the Tile API in the admin unit, which prints no Tile API accessor of its own.
void _checkUnits(Model model) {
  final groups = <String, ({Unit unit, String site})>{};
  for (final operation in model.rest.operations) {
    final group = operation.namespace?.split('.').first;
    if (group == null) continue;
    final first = groups.putIfAbsent(
      group,
      () => (unit: operation.unit, site: operation.site),
    );
    if (first.unit != operation.unit) {
      throw PrinterError(
        '${operation.site}: an operation of the `$group` group in the ${operation.unit.name} '
        'unit, where ${first.site} puts the group in the ${first.unit.name} unit: a group hangs '
        'on one unit',
      );
    }
  }
  for (final (site, unit) in [
    for (final operation in model.tiles.operations)
      (operation.site, operation.unit),
    for (final template in [...model.rest.templates, ...model.tiles.templates])
      (template.site, template.unit),
    for (final schema in model.tiles.schemas) (schema.path, schema.unit),
  ]) {
    if (unit != Unit.core) {
      throw PrinterError(
        '$site: of the ${unit.name} unit, which holds no route a map fetches and nothing of the '
        'Tile API',
      );
    }
  }
}

/// Resolves every type a template names, which no method prints: its parameters, the headers
/// its success declares, the metadata its errors add and the documents its route answers.
void _checkTemplates(List<Operation> templates, Space space) {
  for (final template in templates) {
    for (final parameter in [
      ...template.pathParameters,
      ...template.queryParameters,
    ]) {
      resolves(parameter.type, space, template.site);
    }
    for (final response in template.successResponses) {
      for (final header in response.headers) {
        resolves(header.type, space, template.site);
      }
    }
    for (final error in template.errors) {
      if (error.metadata case final metadata?) {
        resolves(metadata.type, space, template.site);
      }
    }
    if (template.success case BinarySuccess(:final documents)) {
      for (final document in documents) {
        resolves(document.type, space, template.site);
      }
    }
  }
}
