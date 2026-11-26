import 'package:path/path.dart' as p;

import '../model/printer_error.dart';
import '../model/unit.dart';
import '../text/source_writer.dart';
import 'printed_files.dart';

/// The libraries a printed file reaches by a prefix, and the prefix each one takes.
///
/// No contract name is any of them, so no member a printed class declares can shadow one inside
/// its body; a member that would is refused (SPEC.md section 3). Each is the core's but the admin
/// unit's own types, `admin_schema`, the REST types only that unit reaches.
enum Prefixed {
  /// `dart:core`, imported under a prefix so no name the contract adds shadows a core one.
  core('core', 'dart:core'),

  /// `dart:typed_data`.
  typedData('typed_data', 'dart:typed_data'),

  /// The printed wire helpers.
  wire('wire', 'lib/src/generated/wire.dart'),

  /// The GeoJSON geometries, declared once by hand.
  rfc7946('rfc7946', 'lib/src/geojson/contracts/geojson.dart'),

  /// The web address, `Url`, declared once by hand, which holds a URI's text as it was written.
  rfc3986('rfc3986', 'lib/src/transport/contracts/url.dart'),

  /// The transport's seam, reached from a surface's own types.
  transport('transport', 'lib/src/transport/contracts/operation_caller.dart'),

  /// The REST surface's library: the core's types.
  restSchema('rest_schema', 'lib/rest_schema.dart'),

  /// The admin unit's library: the REST types only that unit reaches.
  adminSchema('admin_schema', 'lib/admin_schema.dart'),

  /// The Tile API surface's library.
  tileSchema('tile_schema', 'lib/tile_schema.dart'),

  /// The Data API surface's library.
  dataSchema('data_schema', 'lib/data_schema.dart');

  const Prefixed(this.prefix, this.target);

  /// The import's prefix, which every use of a name it provides is written under.
  final String prefix;

  /// The library, `dart:` or a path from its package's root.
  final String target;

  /// The library as a printed file imports it: `dart:` as it is, the admin unit's types from that
  /// unit's package, and every other from the core's.
  String get printedTarget {
    if (target.startsWith('dart:')) return target;
    return this == adminSchema ? Unit.admin.at(target) : Unit.core.at(target);
  }

  /// Every prefix a printed file may use, which no printed member may be named.
  static final Set<String> names = {for (final value in values) value.prefix};
}

/// The transport's contracts, the core's, which a file outside the surfaces imports without a
/// prefix.
enum Seam {
  /// `OperationCaller`, the request bodies, `PagedQuery`.
  caller('lib/src/transport/contracts/operation_caller.dart'),

  /// `OperationDeclaration` and its parts.
  declaration('lib/src/transport/contracts/operation_declaration.dart'),

  /// `Response`, what an operation answering with JSON returns.
  response('lib/src/transport/contracts/response.dart'),

  /// `BinaryResponse`, what an operation answering with a file returns.
  binary('lib/src/transport/contracts/binary_response.dart'),

  /// `EventStream`, what an operation answering with an event stream returns.
  events('lib/src/events/contracts/event_stream.dart'),

  /// `RequestOptions`.
  options('lib/src/transport/contracts/request_options.dart'),

  /// `PageWalk`, whose `defaultPageSize` a printed walk asks a page for where its caller names no
  /// size.
  pagination('lib/src/pagination/pagination.dart');

  const Seam(this.target);

  /// The library's path from the core's package root.
  final String target;
}

/// One printed Dart file: its path from the directory the packages sit in, the imports its body
/// names, and the body.
final class DartFile {
  /// A file at [path], from the directory the packages sit in, opening with the header [header]
  /// answers, which names `implementation_imports` where the file imports another package's
  /// `lib/src/`.
  DartFile(this.path, this.header);

  /// The file's path from the directory the packages sit in, `mountaya_client/lib/…`.
  final String path;

  /// The generated header the file opens with.
  final String Function({required bool implementationImports}) header;

  /// The writer the file's declarations are printed into, below its imports.
  final SourceWriter writer = SourceWriter();

  final Map<String, ({String? prefix, Set<String> names})> _imports = {};

  /// The unit whose package the file is in.
  Unit get unit => UnitPackage.of(path);

  /// Registers an import of [target] (`dart:`, `package:` or a printed path, from the directory
  /// the packages sit in), under [prefix], or bare for the [names] it provides.
  ///
  /// An import is written only where the body's code, its comments and string literals aside,
  /// uses its prefix or one of its names.
  ///
  /// A path of the file's own package is imported by its relative path, and one of another
  /// package by its `package:` URI; a file of the core importing the admin unit's is refused,
  /// since the core names nothing of the admin unit (SPEC.md section 3).
  void import(
    String target, {
    String? prefix,
    Iterable<String> names = const [],
  }) {
    final uri = target.startsWith('dart:') || target.startsWith('package:')
        ? target
        : _uriOf(target);
    if (uri == null) return;
    final existing = _imports[uri];
    if (existing != null && existing.prefix != prefix) {
      throw PrinterError('$path: `$uri` imported under two prefixes');
    }
    _imports[uri] = (prefix: prefix, names: {...?existing?.names, ...names});
  }

  /// [name] reached through [library]'s prefix, the import registered.
  String prefixed(Prefixed library, String name) {
    import(library.printedTarget, prefix: library.prefix);
    return '${library.prefix}.$name';
  }

  /// `core.<name>`.
  String core(String name) => prefixed(Prefixed.core, name);

  /// `wire.<name>`.
  String wire(String name) => prefixed(Prefixed.wire, name);

  /// [name] from the transport's [seam], imported without a prefix.
  String seam(Seam seam, String name) {
    import(Unit.core.at(seam.target), names: [name]);
    return name;
  }

  String? _uriOf(String target) {
    if (target == path) return null;
    final home = unit;
    final there = UnitPackage.of(target);
    if (there == home) {
      return p.posix.relative(target, from: p.posix.dirname(path));
    }
    if (home == Unit.core) {
      throw PrinterError(
        '$path: names `$target`, the ${there.name} unit\'s, and the core names nothing of '
        'the ${there.name} unit',
      );
    }
    final inPackage = target.substring(there.package.length + 1);
    if (!inPackage.startsWith('lib/')) {
      throw PrinterError('$path: `$target` is outside its package\'s lib/');
    }
    return 'package:${there.package}/${inPackage.substring('lib/'.length)}';
  }

  /// The file's text: its header, the imports its code uses in groups, and its body.
  String get text {
    final body = writer.text;
    final code = codeOf(body);
    final dart = <String>[];
    final packages = <String>[];
    final relative = <String>[];
    var implementationImports = false;
    for (final MapEntry(key: uri, value: (:prefix, :names))
        in _imports.entries) {
      final used = prefix != null
          ? RegExp('(?<![A-Za-z0-9_\$.])${RegExp.escape(prefix)}\\.')
                .hasMatch(code)
          : names.any(
              (name) => RegExp(
                '(?<![A-Za-z0-9_\$.])${RegExp.escape(name)}(?![A-Za-z0-9_\$])',
              ).hasMatch(code),
            );
      if (!used) continue;
      final line = "import '$uri'${prefix == null ? '' : ' as $prefix'};";
      if (uri.startsWith('package:') &&
          !uri.startsWith('package:${unit.package}/') &&
          uri.contains('/src/')) {
        implementationImports = true;
      }
      (uri.startsWith('dart:')
              ? dart
              : uri.startsWith('package:')
              ? packages
              : relative)
          .add(line);
    }
    dart.sort();
    packages.sort();
    relative.sort();
    final out = StringBuffer(
      header(implementationImports: implementationImports),
    );
    if (dart.isNotEmpty) out.write('\n${dart.join('\n')}\n');
    if (packages.isNotEmpty) out.write('\n${packages.join('\n')}\n');
    if (relative.isNotEmpty) out.write('\n${relative.join('\n')}\n');
    if (body.trim().isNotEmpty) out.write('\n$body');
    return out.toString();
  }
}

/// [source] with its comments and string literals blanked, so a name a description or a wire
/// key holds is not read as one the code uses.
String codeOf(String source) {
  final out = StringBuffer();
  var i = 0;
  while (i < source.length) {
    if (source.startsWith('//', i)) {
      final end = source.indexOf('\n', i);
      i = end < 0 ? source.length : end;
      continue;
    }
    final raw = source.startsWith("r'", i);
    final start = raw ? i + 1 : i;
    if (source.startsWith("'", start) &&
        (raw || i == 0 || !RegExp('[A-Za-z0-9_]').hasMatch(source[i - 1]))) {
      final triple = source.startsWith("'''", start);
      final quote = triple ? "'''" : "'";
      var j = start + quote.length;
      while (j < source.length && !source.startsWith(quote, j)) {
        j += !raw && source[j] == '\\' ? 2 : 1;
      }
      out.write("''");
      i = j + quote.length;
      continue;
    }
    out.write(source[i]);
    i++;
  }
  return out.toString();
}
