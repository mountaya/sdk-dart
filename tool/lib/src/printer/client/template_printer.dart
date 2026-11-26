import '../model/operation.dart';
import '../model/printer_error.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'printed_files.dart';
import 'space.dart';

/// Prints a surface's templates, the routes marked `x-sdk-ignore`, as URL template constants a
/// map renderer reads, never as methods a caller awaits (SPEC.md section 3).
///
/// Answers the class printed, or `null` where the surface has no template.
({String name, String path})? printTemplates(
  PrintedFiles files,
  Space space,
  List<Operation> templates,
) {
  if (templates.isEmpty) return null;
  final name = '${space.key == 'rest' ? 'Rest' : 'Tile'}Templates';
  final path = Unit.core.at(
    'lib/src/generated/templates/${DartText.snakeCase(name)}.dart',
  );
  final file = files.open(path);
  final w = file.writer;
  file.import(
    Unit.core.at('lib/src/generated/url_template.dart'),
    names: const ['UrlTemplate'],
  );
  w.doc(
    'The routes of ${space.title} a map renderer fetches on its own, the tiles and the base '
    "map's style, TileJSON, sprite and glyph documents: URL templates, resolved against the "
    'surface\'s origin, which no method binds.',
  );
  w.block('abstract final class $name {', () {
    final names = <String>{};
    for (final template in templates) {
      final id = template.operationId;
      if (!DartText.isMemberName(id) || !names.add(id)) {
        throw PrinterError(
          '${template.site}: `$id` is no name a template can take',
        );
      }
      final placed = [...template.pathParameters]
        ..sort(
          (a, b) => template.path
              .indexOf('{${a.name}}')
              .compareTo(template.path.indexOf('{${b.name}}')),
        );
      for (final parameter in placed) {
        if (!template.path.contains('{${parameter.name}}')) {
          throw PrinterError(
            '${template.site}: `${parameter.name}` is not in the path',
          );
        }
      }
      final success = template.success;
      if (success is! BinarySuccess) {
        throw PrinterError('${template.site}: a template that is not binary');
      }
      final doc = StringBuffer('`$id`');
      doc.write(template.summary == null ? '.' : ': ${template.summary}');
      if (template.description case final description?) {
        doc.write('\n\n$description');
      }
      if (names.length > 1) w.line();
      w.doc(doc.toString());
      List<Code> strings(Iterable<String> values) => [
        for (final value in values) Atom(DartText.literal(value)),
      ];
      w.assignment(
        'static const UrlTemplate $id',
        Call('UrlTemplate', [
          Named('operationId', Atom(DartText.literal(id))),
          Named('path', Atom(DartText.literal(template.path))),
          Named(
            'pathParameters',
            Collection.list(strings(placed.map((p) => p.name))),
          ),
          Named(
            'queryParameters',
            Collection.list(
              strings(template.queryParameters.map((p) => p.name)),
            ),
          ),
          Named('mediaTypes', Collection.list(strings(success.mediaTypes))),
        ]),
      );
    }
  });
  files.emit(file);
  return (name: name, path: path);
}
