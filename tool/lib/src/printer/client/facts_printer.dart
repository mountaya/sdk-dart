import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'data_operation_printer.dart';
import 'data_printer.dart';
import 'operation_printer.dart';
import 'printed_files.dart';
import 'shape.dart';
import 'surface_printer.dart';
import 'webhook_printer.dart';

/// Prints [unit]'s `lib/src/generated/facts.dart`: every declaration the unit prints, the core's
/// field trees, the reading of every type the unit prints and, in the unit that receives them,
/// the class of every webhook event type, for the tests that hold them to `sdk/model.json`.
///
/// Nothing a package's barrel reaches imports it, so a release build compiled ahead of time still
/// drops every operation and type an app never calls (SPEC.md section 3). The core's facts hold
/// the Tile API's and the Data API's tables beside its REST operations; the admin unit's hold its
/// REST operations, its types and the webhook events.
void printFacts(
  PrintedFiles files, {
  required Unit unit,
  required OperationPrinter operations,
  required SurfacePrinter rest,
  SurfacePrinter? tiles,
  DataOperationPrinter? data,
  DataPrinter? dataTypes,
  WebhookPrinter? webhooks,
}) {
  final file = files.open(unit.at('lib/src/generated/facts.dart'));
  final w = file.writer;
  final c = file.core;
  final declaration = file.seam(Seam.declaration, 'OperationDeclaration');
  Code list(List<Declared> declared) => Collection.list([
    for (final item in declared) Atom(_from(file, item.path, item.constant)),
  ]);
  w.doc(
    'Every REST operation\'s declaration ${unit == Unit.core ? 'the core prints' : 'the admin unit prints'}, '
    'in the model\'s order.',
  );
  w.assignment(
    'const ${c('List')}<$declaration> restOperations',
    list(operations.restDeclarations[unit] ?? const []),
  );
  if (unit == Unit.core) {
    w.line();
    w.doc('Every Tile API operation\'s declaration, in the model\'s order.');
    w.assignment(
      'const ${c('List')}<$declaration> tileOperations',
      list(operations.tileDeclarations),
    );
  }
  if (data != null) {
    final dataDeclaration = file.seam(Seam.declaration, 'DataOperation');
    w.line();
    w.doc('Every Data API operation\'s declaration, in the model\'s order.');
    w.assignment(
      'const ${c('List')}<$dataDeclaration> dataOperations',
      Collection.list([
        for (final item in data.declared)
          Atom(_from(file, data.accessor.path, item.declaration)),
      ]),
    );
    w.line();
    w.doc('Every Data API operation\'s field tree, by the operation\'s name.');
    w.assignment(
      'const ${c('Map')}<${c('String')}, ${c('Map')}<${c('String')}, ${c('Object')}?>> dataFieldTrees',
      Collection.braces([
        for (final item in data.declared)
          Named(
            DartText.literal(item.operation),
            Atom(_from(file, data.accessor.path, item.tree)),
          ),
      ]),
    );
  }
  final reading =
      '${c('Map')}<${c('String')}, ${c('Object')}? Function(${c('Object')}?)>';
  for (final (surface, name) in [
    (rest, 'rest'),
    if (tiles != null) (tiles, 'tile'),
  ]) {
    w.line();
    w.doc(
      'Reads the wire JSON of each type ${surface.space.title} answers or is sent'
      '${unit == Unit.core ? '' : ' that the admin unit prints'}, by its name, and writes it back.',
    );
    final shapes = SurfaceShapes(surface.space, file);
    w.assignment(
      'final $reading ${name}RoundTrips',
      Collection.braces([
        for (final MapEntry(key: type, value: kind) in surface.printed.entries)
          if (surface.space.unitOf(type) == unit)
            if (_roundTrip(file, shapes, type, kind) case final code?)
              Named(DartText.literal(type), Closure('(json)', code)),
      ]),
    );
  }
  if (dataTypes != null) {
    w.line();
    w.doc(
      'Reads the wire JSON of each Data API type, by its name, and writes it back.',
    );
    final dataShapes = DataShapes(dataTypes.data, file);
    w.assignment(
      'final $reading dataRoundTrips',
      Collection.braces([
        for (final MapEntry(key: type, value: kind)
            in dataTypes.printed.entries)
          Named(
            DartText.literal(type),
            Closure(
              '(json)',
              kind == 'enum'
                  ? Call('${dataShapes.refer(type)}.fromJson', const [
                      Atom('json'),
                    ])
                  : Suffixed(
                      Call('${dataShapes.refer(type)}.fromJson', const [
                        Atom('json'),
                      ]),
                      '.toJson()',
                    ),
            ),
          ),
      ]),
    );
  }
  if (webhooks != null &&
      webhooks.unit == unit &&
      webhooks.eventTypes.isNotEmpty) {
    w.line();
    w.doc('The class each webhook event type is read as, by the type.');
    w.assignment(
      'const ${c('Map')}<${c('String')}, ${c('Type')}> webhookEventTypes',
      Collection.braces([
        for (final MapEntry(key: type, value: name)
            in webhooks.eventTypes.entries)
          Named(
            DartText.literal(type),
            Atom(_from(file, webhooks.printed[name] ?? '', name)),
          ),
      ]),
    );
  }
  files.emit(file);
}

String _from(DartFile file, String path, String name) {
  file.import(path, names: [name]);
  return name;
}

Code? _roundTrip(
  DartFile file,
  SurfaceShapes shapes,
  String type,
  String kind,
) {
  switch (kind) {
    case 'object' || 'union' || 'inlineUnion':
      return Suffixed(
        Call('${shapes.refer(type)}.fromJson', const [Atom('json')]),
        '.toJson()',
      );
    case 'enum':
      return Call('${shapes.refer(type)}.fromJson', const [Atom('json')]);
    case 'alias' || 'geojson':
      final node = RefNode(name: type, nullable: false);
      final shape = shapes.of(node, usage: const ['response']);
      final nullable = shapes.nullable(node);
      final read = Call(
        (nullable ? shape.nullableReader(file) : shape.reader).flat,
        const [Atom('json')],
      );
      return writeValue(shape, read, file, nullable: nullable);
    default:
      return null;
  }
}
