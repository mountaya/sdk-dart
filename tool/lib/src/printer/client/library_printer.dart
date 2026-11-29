import '../model/printer_error.dart';
import '../model/unit.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'operation_printer.dart';
import 'printed_files.dart';

/// Prints a public library of types in [unit]'s package, `lib/rest_schema.dart` or the admin
/// unit's `lib/admin_schema.dart`, exporting each of its [types] by name, each a path from the
/// directory the packages sit in: a consumer imports it under a prefix, since many names exist on
/// more than one surface and the contract's `Error` would shadow `dart:core`'s (SPEC.md section 3).
void printSurfaceLibrary(
  PrintedFiles files, {
  required Unit unit,
  required Prefixed library,
  required String title,
  required Map<String, String> types,
}) {
  final whole = unit == Unit.core
      ? 'Every type $title sends or receives, named as the contract names it.'
      : 'Every type $title sends or receives that only the admin unit reaches, named as the '
            'contract names it: the types of its operations and of the webhook events.\n\n'
            'The core\'s are `package:${Unit.core.package}/${Prefixed.restSchema.prefix}.dart`\'s.';
  final out = StringBuffer(files.header)
    ..write('\n')
    ..write(
      DartText.docLines(
        '$whole\n\n'
        "Import it under a prefix, `import 'package:${unit.package}/${library.prefix}.dart' as "
        "${library.prefix};`, and name a type `${library.prefix}.<Type>`: many names exist on more "
        'than one surface, not always with one shape, and some would shadow a name `dart:core` '
        'publishes in every file that imported them bare.',
        0,
      ).join('\n'),
    )
    ..write('\nlibrary;\n\n');
  final exports = [
    for (final MapEntry(key: name, value: path) in types.entries)
      (path: _inLib(unit, path), name: name),
  ]..sort((a, b) => a.path.compareTo(b.path));
  for (final export in exports) {
    out.write(exportLine(export.path, [export.name]));
  }
  files.write(unit.at('lib/${library.prefix}.dart'), out.toString());
}

/// [path], a printed path of [unit]'s package, from that package's `lib/`.
String _inLib(Unit unit, String path) {
  final prefix = unit.at('lib/');
  if (!path.startsWith(prefix)) {
    throw PrinterError('`$path` is outside `$prefix`, which a library exports');
  }
  return path.substring(prefix.length);
}

/// The form the API reads a version in (`transport.client-header`): `MAJOR.MINOR.PATCH`, each
/// part one to nine ASCII digits with no leading zero but a lone `0`. A version in any other
/// form, a prerelease's or a build's suffix among them, would read as this SDK with no version.
final RegExp _releaseVersion = RegExp(
  r'^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$',
);

/// Prints `packageVersion`, the packages' own version, read from `mountaya_client`'s pubspec:
/// the version every request names the SDK by in `X-Mountaya-Client`, never the contract's tag.
/// A version the API does not read is refused, so the printer never prints one.
void printPackageVersion(PrintedFiles files, String version) {
  if (!_releaseVersion.hasMatch(version)) {
    throw PrinterError(
      '`$version` is no package version: one is MAJOR.MINOR.PATCH, each part one to nine '
      'digits with no leading zero, the only form the API reads',
    );
  }
  final file = files.open(
    Unit.core.at('lib/src/generated/package_version.dart'),
  );
  file.import('package:meta/meta.dart', names: const ['internal']);
  file.writer.doc(
    "The packages' own version, printed from `mountaya_client`'s pubspec, which every request "
    'names the SDK by in `X-Mountaya-Client`. It moves with a release, never with the '
    "contract's tag, which is `schemaVersion`. It is the transport's own, and no library a "
    'consumer imports publishes it, as neither native SDK does.',
  );
  file.writer.line('@internal');
  file.writer.line(
    'const ${file.core('String')} packageVersion = ${DartText.literal(version)};',
  );
  files.emit(file);
}

/// Prints `schemaVersion`, the contract's tag, and beside it `modelDigest`, the digest of the
/// files the surface was printed from (`sdk/SPEC.md` section 11).
void printSchemaVersion(PrintedFiles files) {
  final file = files.open(
    Unit.core.at('lib/src/generated/schema_version.dart'),
  );
  final string = file.core('String');
  file.writer
    ..doc(
      'The contract tag this surface was printed from, which is the tag its behaviour is '
      'proven against.',
    )
    ..line('const $string schemaVersion = ${DartText.literal(files.contract)};')
    ..line()
    ..doc(
      'The digest of the files this surface and the elements\' data were printed from, '
      "the contract's `sdk/model.json` and its `sdk/elements/` tables: SHA-256 in lowercase "
      'hexadecimal, as `sdk/SPEC.md` section 11 defines it. It names the exact model a '
      'surface printed between two tags was printed from, which `schemaVersion` cannot, and '
      'the conformance report carries it.',
    )
    // The digest is longer than a line holds beside its declaration, so it is written on the
    // next, as `dart format` lays it out.
    ..line('const $string modelDigest =')
    ..line('    ${DartText.literal(files.modelDigest)};');
  files.emit(file);
}

/// Prints `GeneratedSurface`, which holds a getter for each group of the Map Studio API, for
/// the Tile API and for the Data API, each answering the printed accessor its operations hang
/// on.
///
/// No table of every operation is reachable from it: each method names its own facts, its own
/// field tree and its own decoder, so a release build keeps only what an app calls.
void printGeneratedSurface(PrintedFiles files, Map<String, Accessor> groups) {
  final file = files.open(
    Unit.core.at('lib/src/generated/generated_surface.dart'),
  );
  final w = file.writer;
  final caller = file.seam(Seam.caller, 'OperationCaller');
  w.doc(
    'The printed surface of the contract: a getter for each group of the Map Studio API, '
    'and one for the Tile API and the Data API, each answering the accessor its operations '
    'hang on, `studio.itineraries.postItineraryDuplicate(...)`.\n\n'
    'The client holds one, and every operation it calls goes through the transport handed '
    'in.',
  );
  w.block('final class GeneratedSurface {', () {
    w.doc(
      'The surface, every operation called through the transport handed in.',
    );
    w.line('const GeneratedSurface(this._caller);');
    w.line();
    w.line('final $caller _caller;');
    for (final MapEntry(key: getter, value: accessor) in groups.entries) {
      final factory = accessorFactoryName(accessor.name);
      file.import(accessor.path, names: [accessor.name, factory]);
      w.line();
      w.doc(accessor.doc);
      w.line('${accessor.name} get $getter => $factory(_caller);');
    }
  });
  files.emit(file);
}

/// Prints [unit]'s `lib/src/generated/generated.dart`, the library its package's barrel exports
/// the printed names it publishes from, each by the printed path that declares it: the core's
/// accessors, templates, `schemaVersion` and `modelDigest`, and the admin unit's accessors and
/// webhook events.
///
/// The surfaces' types are published by their own libraries, and `GeneratedSurface` and
/// `packageVersion` are the core's own.
void printTopicLibrary(
  PrintedFiles files,
  Unit unit,
  Map<String, String> published,
) {
  final doc = unit == Unit.core
      ? "The printed names the client's barrel publishes: the accessors its operations hang "
            'on, the URL templates, `schemaVersion` and `modelDigest`, and `ApiErrorCode`, the '
            'code an error of any surface carries. The types each surface '
            'sends and receives '
            'are published by `rest_schema.dart`, `tile_schema.dart` and `data_schema.dart`, and '
            "`GeneratedSurface` is the client's own."
      : "The printed names the admin unit's barrel publishes: the accessors its operations hang "
            'on and the webhook events. The types only the unit reaches are published by '
            '`admin_schema.dart`, and the core\'s by the client\'s `rest_schema.dart`.';
  final out = StringBuffer(files.header)
    ..write('\n')
    ..write(DartText.docLines(doc, 0).join('\n'))
    ..write('\nlibrary;\n\n');
  final byPath = <String, List<String>>{};
  for (final MapEntry(key: name, value: path) in published.entries) {
    byPath.putIfAbsent(path, () => []).add(name);
  }
  final generated = unit.at('lib/src/generated/');
  final paths = byPath.keys.toList()..sort();
  for (final path in paths) {
    if (!path.startsWith(generated)) {
      throw PrinterError(
        '`$path` is outside `$generated`, which `generated.dart` exports',
      );
    }
    final names = (byPath[path] ?? const [])..sort();
    out.write(exportLine(path.substring(generated.length), names));
  }
  files.write(unit.at('lib/src/generated/generated.dart'), out.toString());
}

/// `export '[uri]' show [names];`, the `show` clause on a line of its own where the whole does not
/// fit, as `dart format` lays it out.
String exportLine(String uri, List<String> names) {
  final line = "export '$uri' show ${names.join(', ')};";
  if (line.length <= DartText.width) return '$line\n';
  return "export '$uri'\n    show ${names.join(', ')};\n";
}
