import '../model/printer_error.dart';
import '../model/unit.dart';
import 'dart_file.dart';

/// Where each unit of the client is printed: the package it is, by its directory under
/// `packages/` (SPEC.md section 3).
extension UnitPackage on Unit {
  /// The package the unit is printed into.
  String get package => switch (this) {
    Unit.core => 'mountaya_client',
    Unit.admin => 'mountaya_admin',
  };

  /// [path], from the unit's package root, as the printer names a printed file: from the
  /// directory the packages sit in, `mountaya_client/lib/src/generated/wire.dart`.
  String at(String path) => '$package/$path';

  /// The unit whose package the printed [path] is in.
  static Unit of(String path) {
    for (final unit in Unit.values) {
      if (path.startsWith('${unit.package}/')) return unit;
    }
    throw PrinterError('`$path` is in no package this printer prints');
  }
}

/// The files one run prints, by path from the directory the packages sit in, each opening with the
/// header.
final class PrintedFiles {
  /// The files of a run printing from the contract tagged [contract], whose model and elements'
  /// tables digest to [modelDigest].
  PrintedFiles(this.contract, {required this.modelDigest});

  /// The contract's tag.
  final String contract;

  /// The digest of the files the run prints from, `modelDigest` (`sdk/SPEC.md` section 11).
  final String modelDigest;

  /// The printed files' text, by path from the directory the packages sit in.
  final Map<String, String> files = {};

  /// The lints a contract name trips, which every printed file suppresses: a property's casing is
  /// the contract's, and its descriptions are prose that may hold angle brackets.
  ///
  /// An enum member is printed in lowerCamelCase (SPEC.md section 3), so no printed constant
  /// needs one.
  static const List<String> suppressed = [
    'non_constant_identifier_names',
    'unintended_html_in_doc_comment',
  ];

  /// The lint a printed file of the admin unit trips where it imports the core's `lib/src/`: the
  /// core's printed helpers, its seam and its printed types, which no library a consumer imports
  /// publishes (SPEC.md section 3).
  static const String implementationImports = 'implementation_imports';

  /// The header every printed file opens with.
  String get header => headerOf(implementationImports: false);

  /// The header a printed file opens with, naming [implementationImports] among the lints it
  /// suppresses where the file imports another package's `lib/src/`.
  String headerOf({required bool implementationImports}) {
    final lints = [
      if (implementationImports) PrintedFiles.implementationImports,
      ...suppressed,
    ];
    return '// GENERATED FILE. DO NOT EDIT.\n'
        '//\n'
        '// Printed by `dart run tool/generate.dart` from `sdk/model.json` of\n'
        '// mountaya/schemas, contract $contract, model digest\n'
        '// $modelDigest.\n'
        '// Every name is the contract\'s, verbatim, its casing included, but an\n'
        '// enum member\'s, which is its words in lowerCamelCase (SPEC.md section 3):\n'
        '// a wrong shape is a defect in the contract\'s description, fixed there and\n'
        '// printed again.\n'
        '\n'
        '// ignore_for_file: ${lints.join(', ')}\n';
  }

  /// A new file at [path], from the directory the packages sit in.
  DartFile open(String path) => DartFile(path, headerOf);

  /// Records [file], refusing a second file at its path.
  void emit(DartFile file) => write(file.path, file.text);

  /// Records [text] at [path], refusing a second file at it.
  void write(String path, String text) {
    if (files.containsKey(path)) {
      throw PrinterError('two printed files at `$path`');
    }
    files[path] = text;
  }
}
