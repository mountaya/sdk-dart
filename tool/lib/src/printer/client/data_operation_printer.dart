import '../model/data_surface.dart';
import '../model/printer_error.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'data_printer.dart';
import 'operation_printer.dart';
import 'printed_files.dart';

/// The printer of the Data API's operations into the `Data` accessor: for each one a
/// `DataOperation` carrying its document verbatim and its field tree, its `selection`, in the
/// contract's selection form and the SDL's order, and a method taking `input:`, `select:` and
/// `options:` (SPEC.md sections 3 and 4).
final class DataOperationPrinter {
  /// A printer of [data] into [files].
  DataOperationPrinter(this.data, this.files);

  /// The Data API's namespace.
  final DataSpace data;

  /// Where the files go.
  final PrintedFiles files;

  /// Every operation's declaration and field tree, in the model's order.
  final List<({String declaration, String tree, String operation})> declared =
      [];

  /// The accessor printed.
  late final Accessor accessor = (
    name: 'Data',
    path: Unit.core.at('lib/src/generated/accessors/data.dart'),
    doc:
        'The operations of the Data API, one method to an operation. A `select` narrows '
        'the document sent and never the type returned: a field the selection leaves out is '
        '`null` in the result.',
  );

  /// Prints the accessor.
  void printAll() {
    final file = files.open(accessor.path);
    final w = file.writer;
    final c = file.core;
    final shapes = DataShapes(data, file);
    final declaration = file.seam(Seam.declaration, 'DataOperation');
    for (final operation in data.surface.operations) {
      if (data.kinds[operation.input] != DataKind.input) {
        throw PrinterError(
          'data.${operation.name}: the input `${operation.input}` is no input type',
        );
      }
      final result = _object(operation.resultType, 'data.${operation.name}');
      _checkTree(operation.selection, result, 'data.${operation.name}');
      final constant = '${operation.name}Declaration';
      final tree = '${operation.name}FieldTree';
      w.doc(
        'The facts of `${operation.name}` the transport reads, as `sdk/model.json` '
        'states them, its document the one sent where the caller selects nothing.',
      );
      w.assignment(
        'const $declaration $constant',
        Call(declaration, [
          Named('name', Atom(DartText.literal(operation.name))),
          Named('inputType', Atom(DartText.literal(operation.inputType))),
          Named('resultType', Atom(DartText.literal(operation.resultType))),
          Named(
            'timeout',
            Call(c('Duration'), [
              Named('milliseconds', Atom('${operation.timeoutMs}')),
            ]),
          ),
          Named('credentials', credentialsCode(file, operation.credentials)),
          Named(
            'successStatuses',
            successStatusesCode(operation.successResponses),
          ),
          Named(
            'successHeaders',
            successHeadersCode(operation.successResponses),
          ),
          Named('document', Atom(documentLiteral(operation.document))),
          Named('selection', Atom(tree)),
        ]),
      );
      w.line();
      w.doc(
        'Every field of `${operation.resultType}`, the result of `${operation.name}`, in the '
        "schema's order: its full selection, in the form a `select` is written in.",
      );
      w.assignment(
        'const ${c('Map')}<${c('String')}, ${c('Object')}?> $tree',
        _tree(operation.selection),
      );
      w.line();
      declared.add((
        declaration: constant,
        tree: tree,
        operation: operation.name,
      ));
    }
    w.doc(accessor.doc);
    w.block('final class ${accessor.name} {', () {
      printAccessorHead(
        file,
        accessor,
        'The operations, each called through the transport handed in.',
      );
      final methods = <String>{};
      for (final operation in data.surface.operations) {
        if (!DartText.isMemberName(operation.name) ||
            !methods.add(operation.name)) {
          throw PrinterError('data.${operation.name}: no method name');
        }
        w.line();
        final doc = StringBuffer(
          operation.description ?? "The contract's `${operation.name}`.",
        );
        doc.write(
          '\n\n`select` narrows the document to the fields it names, written as '
          '`${operation.name}FieldTree` is; left `null`, every field is selected. '
          '`options` overrides what one call may of the client\'s configuration.',
        );
        w.doc(doc.toString());
        if (operation.deprecated) {
          w.line(
            '@${c('Deprecated')}(${DartText.literal(DartText.firstSentence(operation.description))})',
          );
        }
        final input = shapes.refer(operation.input);
        final result = shapes.refer(operation.resultType);
        w.signature(
          '${c('Future')}<$result> ${operation.name}',
          [
            'required $input input',
            '${c('Map')}<${c('String')}, ${c('Object')}?>? select',
            '${file.seam(Seam.options, 'RequestOptions')}? options',
          ],
          named: true,
          body: Call('_caller.data', [
            Atom('${operation.name}Declaration'),
            const Named('input', Atom('input.toJson()')),
            Named('decodeResult', Atom('$result.fromJson')),
            const Named('select', Atom('select')),
            const Named('options', Atom('options')),
          ]),
          isAsync: true,
        );
      }
    });
    printAccessorFactory(file, accessor);
    files.emit(file);
  }

  DataObject _object(String name, String site) {
    if (data.kinds[name] != DataKind.object) {
      throw PrinterError('$site: `$name` is no object type');
    }
    return data.surface.objects.firstWhere((object) => object.name == name);
  }

  /// Refuses a selection naming a field its type does not hold, entering an object field with
  /// no fields, or giving fields to a leaf.
  void _checkTree(
    List<SelectionField> selection,
    DataObject type,
    String site,
  ) {
    for (final field in selection) {
      final declared = type.fields
          .where((candidate) => candidate.name == field.name)
          .firstOrNull;
      if (declared == null) {
        throw PrinterError('$site: `${type.name}` holds no `${field.name}`');
      }
      var reference = declared.type;
      while (reference is ListDataType) {
        reference = reference.items;
      }
      final name = (reference as NamedDataType).name;
      final isObject = data.kinds[name] == DataKind.object;
      final fields = field.fields;
      if (isObject != (fields != null)) {
        throw PrinterError(
          '$site: `${type.name}.${field.name}` selected as ${isObject ? 'a leaf' : 'an object'}',
        );
      }
      if (fields != null) _checkTree(fields, _object(name, site), site);
    }
  }

  static Code _tree(List<SelectionField> fields) => Collection.braces([
    for (final field in fields)
      Named(DartText.literal(field.name), switch (field.fields) {
        final children? => _tree(children),
        null => const Atom('true'),
      }),
  ]);

  /// [document] as a Dart literal holding exactly its bytes: a raw multi-line string where no
  /// `'''` and no carriage return is in it, and an escaped one otherwise.
  static String documentLiteral(String document) {
    if (document.contains("'''") ||
        document.contains('\r') ||
        document.startsWith('\n')) {
      return DartText.literal(document);
    }
    return "r'''$document'''";
  }
}
