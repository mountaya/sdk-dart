import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/line_info.dart';

/// One Dart file, parsed without resolution: what every syntactic gate reads.
final class DartSource {
  DartSource._(this.path, this.text, this.unit, this.lineInfo);

  /// Parses the file at [path], tolerating syntax errors, since the analyzer reports those and a
  /// gate reads what it can.
  factory DartSource.read(String path) =>
      DartSource.parse(path, File(path).readAsStringSync());

  /// Parses [text] as the file at [path].
  factory DartSource.parse(String path, String text) {
    final result = parseString(
      content: text,
      path: path,
      featureSet: FeatureSet.latestLanguageVersion(),
      throwIfDiagnostics: false,
    );
    return DartSource._(path, text, result.unit, result.lineInfo);
  }

  /// The file's absolute path.
  final String path;

  /// The file's text.
  final String text;

  /// The parsed unit.
  final CompilationUnit unit;

  /// Where each line starts.
  final LineInfo lineInfo;

  /// The line of [offset], counted from 1.
  int lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;

  /// The URIs the file imports, each with the prefix it is imported under, if any.
  List<({String uri, String? prefix, int line})> get imports => [
    for (final directive in unit.directives)
      if (directive is ImportDirective)
        for (final uri in [
          directive.uri.stringValue,
          for (final configuration in directive.configurations)
            configuration.uri.stringValue,
        ])
          if (uri != null)
            (
              uri: uri,
              prefix: directive.prefix?.name,
              line: lineOf(directive.offset),
            ),
  ];

  /// The URIs the file exports, conditional branches included.
  List<({String uri, int line})> get exports => [
    for (final directive in unit.directives)
      if (directive is ExportDirective)
        for (final uri in [
          directive.uri.stringValue,
          for (final configuration in directive.configurations)
            configuration.uri.stringValue,
        ])
          if (uri != null) (uri: uri, line: lineOf(directive.offset)),
  ];

  /// The files the library includes with `part`.
  List<String> get parts => [
    for (final directive in unit.directives)
      if (directive is PartDirective) ?directive.uri.stringValue,
  ];

  /// Whether the file is a part of another library.
  bool get isPart =>
      unit.directives.any((directive) => directive is PartOfDirective);
}

/// The name a top-level declaration declares, or `null` for an unnamed extension.
String? declaredName(CompilationUnitMember member) => switch (member) {
  ClassDeclaration() => member.namePart.typeName.lexeme,
  MixinDeclaration() => member.name.lexeme,
  EnumDeclaration() => member.namePart.typeName.lexeme,
  ExtensionTypeDeclaration() => member.namePart.typeName.lexeme,
  ExtensionDeclaration() => member.name?.lexeme,
  FunctionDeclaration() => member.name.lexeme,
  TypeAlias() => member.name.lexeme,
  _ => null,
};

/// Every name [unit] declares at the top level, with the line it is declared on, in order.
List<({String name, AstNode node})> topLevelNames(CompilationUnit unit) => [
  for (final member in unit.declarations)
    if (member is TopLevelVariableDeclaration)
      for (final variable in member.variables.variables)
        (name: variable.name.lexeme, node: variable)
    else if (declaredName(member) case final name?)
      (name: name, node: member),
];

/// Whether [name] is library-private.
bool isPrivate(String name) => name.startsWith('_');
