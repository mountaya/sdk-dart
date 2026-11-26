import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';
import 'names.dart';
import 'naming_exemptions.dart';
import 'published_names.dart';

/// What the naming law reads beyond the files themselves: what each package publishes, and the
/// names a consumer imports beside this SDK.
final class NamingContext {
  /// A context of [published] names, by package, and the libraries a consumer imports beside.
  const NamingContext({
    required this.published,
    this.flutterWidgetNames = const {},
    this.coreNames = const {},
  });

  /// What each package publishes, by package name.
  final Map<String, PublishedNames> published;

  /// The names `package:flutter/widgets.dart` exports, which a published Flutter name never
  /// takes; empty where the analyzer could not resolve the library.
  final Set<String> flutterWidgetNames;

  /// The names `dart:core` exports, which no published name takes.
  final Set<String> coreNames;
}

/// The accessor each Flutter package may publish over its own `InheritedWidget`, the package's
/// subject under one spelling (SPEC.md section 5).
const Map<String, String> packageSubjects = {
  'mountaya_elements_flutter': 'MountayaScope',
  'mountaya_navigation_flutter': 'MountayaNavigation',
};

/// The closed handler verbs, Flutter's spelling of the contract's set (SPEC.md section 5).
const Set<String> handlerVerbs = {
  'Changed',
  'Closed',
  'Destroy',
  'Error',
  'Hover',
  'Ready',
  'Selected',
  'Tap',
  'Toggled',
};

/// Words that say what a verb of the set already says, each with the verb that stands instead.
const Map<String, String> handlerSynonyms = {
  'Change': 'Changed',
  'Update': 'Changed',
  'Updated': 'Changed',
  'Edit': 'Changed',
  'Edited': 'Changed',
  'Close': 'Closed',
  'Dismiss': 'Closed',
  'Dismissed': 'Closed',
  'Destroyed': 'Destroy',
  'Dispose': 'Destroy',
  'Disposed': 'Destroy',
  'Teardown': 'Destroy',
  'Unmount': 'Destroy',
  'Unmounted': 'Destroy',
  'Fail': 'Error',
  'Failed': 'Error',
  'Failure': 'Error',
  'Errored': 'Error',
  'Load': 'Ready',
  'Loaded': 'Ready',
  'Mount': 'Ready',
  'Mounted': 'Ready',
  'Select': 'Selected',
  'Pick': 'Selected',
  'Picked': 'Selected',
  'Choose': 'Selected',
  'Chosen': 'Selected',
  'Click': 'Tap',
  'Clicked': 'Tap',
  'Press': 'Tap',
  'Pressed': 'Tap',
  'Tapped': 'Tap',
  'Touch': 'Tap',
  'Touched': 'Tap',
  'Toggle': 'Toggled',
  'Switch': 'Toggled',
  'Switched': 'Toggled',
  'Flip': 'Toggled',
  'Flipped': 'Toggled',
};

/// The words a type filed under `engines` never ends in, since each means `Engine`.
const List<String> engineSynonyms = [
  'Controller',
  'Manager',
  'Session',
  'Service',
  'Coordinator',
];

/// The suffixes that name what a type's author could not.
const List<String> vagueSuffixes = [
  'Helper',
  'Helpers',
  'Util',
  'Utils',
  'Utility',
  'Utilities',
];

/// The first words that mean `Inert`, compared lowercased and whole.
const Set<String> nullObjectWords = {
  'null',
  'noop',
  'nop',
  'dummy',
  'never',
  'silent',
  'no',
};

/// Flutter's widget base classes a published widget extends beside those ending in `Widget`.
const Set<String> widgetBases = {
  'InheritedModel',
  'InheritedNotifier',
  'InheritedTheme',
};

enum _Kind { type, function, variable, member, parameter, enumValue }

final class _Declared {
  _Declared(
    this.name,
    this.kind,
    this.file,
    this.line, {
    required this.isPublished,
    required this.isTopLevel,
  });

  final String name;
  final _Kind kind;
  final String file;
  final int line;
  final bool isPublished;
  final bool isTopLevel;
}

final class _Widget {
  _Widget(
    this.name,
    this.package,
    this.file,
    this.line,
    this.superclass,
    this.fields,
    this.accepted,
    this.accessors,
  );

  final String name;
  final String package;
  final String file;
  final int line;
  final String superclass;

  /// Each field's name and its type as written.
  final Map<String, String> fields;

  /// Every type its fields and constructors' parameters name, as written.
  final List<String> accepted;

  /// Each static `of` or `maybeOf` taking a `BuildContext`, with its return type as written.
  final List<String> accessors;
}

/// Applies the naming law of SPEC.md section 5 to every hand-written library file of the
/// published packages of [workspace].
///
/// The law reads every hand-written name another library can name, published or not; a name
/// leading with `_` is read by no other library and is left alone. The handler, accessor,
/// controlled-pair and component rules read what the public libraries publish alone.
GateReport checkNaming(
  Workspace workspace,
  NamingContext context, {
  Map<String, String> exemptions = namingExemptions,
}) {
  final findings = <Finding>[];
  final declaredNames = <String>{};
  var checked = 0;
  final vocabulary = <String>{
    for (final package in ['mountaya_client', 'mountaya_geo'])
      for (final name in context.published[package]?.names ?? const <String>{})
        if (isUpperCamelCase(name)) name,
  };

  for (final member in workspace.packages) {
    final published =
        context.published[member.name] ??
        PublishedNames.read(member.name, member.directory);
    final isFlutter = member.usesFlutter;
    for (final file in libraryFiles(workspace, member)) {
      final source = DartSource.read(file);
      final relative = workspace.relative(file);
      final inEngines = p.split(file).contains('engines');
      final declarations = _declarations(source, relative, published);
      final widgets = isFlutter
          ? _widgets(source, relative, member.name, published)
          : const <_Widget>[];
      final accessorNames = {
        for (final widget in widgets)
          if (widget.accessors.isNotEmpty) widget.name,
      };
      for (final declared in declarations) {
        checked += 1;
        declaredNames.add(declared.name);
        if (exemptions.containsKey(declared.name)) continue;
        final problems = declared.kind == _Kind.type
            ? _typeProblems(
                declared.name,
                inEngines: inEngines,
                isFlutter: isFlutter,
                isSubjectAccessor:
                    accessorNames.contains(declared.name) &&
                    declared.name == packageSubjects[member.name],
              )
            : _memberProblems(declared);
        if (declared.isPublished && declared.isTopLevel) {
          if (context.coreNames.contains(declared.name)) {
            problems.add(
              'shadows dart:core\'s `${declared.name}` in every file that imports this SDK',
            );
          }
          if (isFlutter && context.flutterWidgetNames.contains(declared.name)) {
            problems.add(
              'shadows `${declared.name}`, which package:flutter/widgets.dart publishes, in every '
              'file that imports both',
            );
          }
        }
        for (final problem in problems) {
          findings.add(
            Finding(
              declared.file,
              '`${declared.name}` $problem',
              line: declared.line,
            ),
          );
        }
      }
      for (final widget in widgets) {
        if (exemptions.containsKey(widget.name)) continue;
        for (final problem in _widgetProblems(widget, vocabulary)) {
          findings.add(
            Finding(
              widget.file,
              '`${widget.name}` $problem',
              line: widget.line,
            ),
          );
        }
      }
    }
  }

  final exempt = [
    for (final name in exemptions.keys.toList()..sort())
      if (declaredNames.contains(name)) name,
  ];
  for (final name in exemptions.keys.toList()..sort()) {
    if (!declaredNames.contains(name)) {
      findings.add(
        Finding(
          'tool/lib/src/gates/rules/naming_exemptions.dart',
          'the exemption `$name` names nothing the tree declares: remove it, or it covers the '
              'next declaration to take that name',
        ),
      );
    }
  }
  return GateReport(
    gate: 'lint:naming',
    checked: '$checked checked, ${exempt.length} exempt',
    findings: findings,
    notes: [
      for (final name in exempt) 'exempt `$name`: ${exemptions[name]}',
      if (context.flutterWidgetNames.isEmpty)
        'package:flutter/widgets.dart did not resolve, so no published Flutter name was compared '
            'with it: run `flutter pub get` at the root',
    ],
  );
}

List<_Declared> _declarations(
  DartSource source,
  String file,
  PublishedNames published,
) {
  final declared = <_Declared>[];
  int line(AstNode node) => source.lineOf(node.offset);
  int tokenLine(Token token) => source.lineOf(token.offset);

  void parameters(FormalParameterList? list, {required bool isPublished}) {
    for (final parameter in list?.parameters ?? const <FormalParameter>[]) {
      final name = parameter.name;
      if (!parameter.isNamed || name == null || isPrivate(name.lexeme)) {
        continue;
      }
      declared.add(
        _Declared(
          name.lexeme,
          _Kind.parameter,
          file,
          tokenLine(name),
          isPublished: isPublished,
          isTopLevel: false,
        ),
      );
    }
  }

  void members(Iterable<ClassMember> body, {required bool isPublished}) {
    for (final member in body) {
      switch (member) {
        case MethodDeclaration():
          if (member.isOperator || isPrivate(member.name.lexeme)) continue;
          declared.add(
            _Declared(
              member.name.lexeme,
              _Kind.member,
              file,
              tokenLine(member.name),
              isPublished: isPublished,
              isTopLevel: false,
            ),
          );
          parameters(member.parameters, isPublished: isPublished);
        case FieldDeclaration():
          for (final variable in member.fields.variables) {
            if (isPrivate(variable.name.lexeme)) continue;
            declared.add(
              _Declared(
                variable.name.lexeme,
                _Kind.member,
                file,
                tokenLine(variable.name),
                isPublished: isPublished,
                isTopLevel: false,
              ),
            );
          }
        case ConstructorDeclaration():
          final name = member.name;
          if (name != null && isPrivate(name.lexeme)) continue;
          if (name != null) {
            declared.add(
              _Declared(
                name.lexeme,
                _Kind.member,
                file,
                tokenLine(name),
                isPublished: isPublished,
                isTopLevel: false,
              ),
            );
          }
          parameters(member.parameters, isPublished: isPublished);
        default:
          break;
      }
    }
  }

  for (final unitMember in source.unit.declarations) {
    switch (unitMember) {
      case TopLevelVariableDeclaration():
        for (final variable in unitMember.variables.variables) {
          final name = variable.name.lexeme;
          if (isPrivate(name)) continue;
          declared.add(
            _Declared(
              name,
              _Kind.variable,
              file,
              tokenLine(variable.name),
              isPublished: published.publishes(source.path, name),
              isTopLevel: true,
            ),
          );
        }
      case FunctionDeclaration():
        final name = unitMember.name.lexeme;
        if (isPrivate(name)) continue;
        final isPublished = published.publishes(source.path, name);
        declared.add(
          _Declared(
            name,
            _Kind.function,
            file,
            line(unitMember),
            isPublished: isPublished,
            isTopLevel: true,
          ),
        );
        parameters(
          unitMember.functionExpression.parameters,
          isPublished: isPublished,
        );
      default:
        final name = declaredName(unitMember);
        if (name == null || isPrivate(name)) continue;
        final isPublished = published.publishes(source.path, name);
        declared.add(
          _Declared(
            name,
            _Kind.type,
            file,
            line(unitMember),
            isPublished: isPublished,
            isTopLevel: true,
          ),
        );
        switch (unitMember) {
          case ClassDeclaration():
            members(unitMember.body.members, isPublished: isPublished);
          case MixinDeclaration():
            members(unitMember.body.members, isPublished: isPublished);
          case ExtensionDeclaration():
            members(unitMember.body.members, isPublished: isPublished);
          case ExtensionTypeDeclaration():
            members(unitMember.body.members, isPublished: isPublished);
          case EnumDeclaration():
            for (final constant in unitMember.body.constants) {
              declared.add(
                _Declared(
                  constant.name.lexeme,
                  _Kind.enumValue,
                  file,
                  tokenLine(constant.name),
                  isPublished: isPublished,
                  isTopLevel: false,
                ),
              );
            }
            members(unitMember.body.members, isPublished: isPublished);
          default:
            break;
        }
    }
  }
  return declared;
}

List<_Widget> _widgets(
  DartSource source,
  String file,
  String package,
  PublishedNames published,
) {
  final widgets = <_Widget>[];
  for (final declaration
      in source.unit.declarations.whereType<ClassDeclaration>()) {
    final name = declaration.namePart.typeName.lexeme;
    if (isPrivate(name) || !published.publishes(source.path, name)) continue;
    final superclass = declaration.extendsClause?.superclass.name.lexeme ?? '';
    final fields = <String, String>{};
    final accepted = <String>[];
    final accessors = <String>[];
    for (final member in declaration.body.members) {
      switch (member) {
        case FieldDeclaration():
          final type = member.fields.type?.toSource() ?? '';
          for (final variable in member.fields.variables) {
            fields[variable.name.lexeme] = type;
          }
          if (type.isNotEmpty) accepted.add(type);
        case ConstructorDeclaration():
          for (final parameter in member.parameters.parameters) {
            if (parameter.type case final type?) accepted.add(type.toSource());
          }
        case MethodDeclaration():
          final named = member.name.lexeme;
          final first = member.parameters?.parameters.firstOrNull;
          if (member.isStatic &&
              (named == 'of' || named == 'maybeOf') &&
              first?.type?.toSource() == 'BuildContext') {
            accessors.add(member.returnType?.toSource() ?? '');
          }
        default:
          break;
      }
    }
    final isWidget =
        superclass.endsWith('Widget') || widgetBases.contains(superclass);
    if (!isWidget && accessors.isEmpty) continue;
    widgets.add(
      _Widget(
        name,
        package,
        file,
        source.lineOf(declaration.offset),
        superclass,
        fields,
        accepted,
        accessors,
      ),
    );
  }
  return widgets;
}

List<String> _typeProblems(
  String name, {
  required bool inEngines,
  required bool isFlutter,
  required bool isSubjectAccessor,
}) {
  final problems = <String>[];
  if (refusedNames[name] case final because?) {
    problems.add('is refused by name: $because');
  }
  if (!isUpperCamelCase(name)) {
    problems.add('is a type and is not UpperCamelCase');
  }
  if (name.startsWith('Mountaya') && name != 'Mountaya' && !isSubjectAccessor) {
    problems.add('leads with `Mountaya`, a prefix the package already says');
  }
  if (inEngines) {
    for (final suffix in engineSynonyms) {
      if (name.endsWith(suffix)) {
        problems.add(
          'ends in `$suffix`, which means `Engine`: a machine is named `…Engine`',
        );
      }
    }
  }
  for (final suffix in vagueSuffixes) {
    if (name.endsWith(suffix)) {
      problems.add(
        'ends in `$suffix`, which names what its author could not: say what it is',
      );
      break;
    }
  }
  if (isFlutter && name.endsWith('Widget') && name != 'Widget') {
    problems.add(
      'ends in `Widget`, the class every widget extends, not what it is on screen',
    );
  }
  problems.addAll(_nullObjectProblems(name));
  if (name.contains('Inert') && !name.startsWith('Inert')) {
    problems.add(
      'carries `Inert` inside it: a null object leads with it, `Inert…`',
    );
  }
  if (capitalAcronym(name) case final acronym?) {
    problems.add(
      'spells the acronym `$acronym` in capitals: an acronym is a word, `HttpClient`',
    );
  }
  return problems;
}

List<String> _memberProblems(_Declared declared) {
  final name = declared.name;
  final problems = <String>[];
  if (!isLowerCamelCase(name)) {
    problems.add(
      RegExp(r'^[A-Z][A-Z0-9_]*$').hasMatch(name)
          ? 'is SCREAMING_CASE: a constant is lowerCamelCase in Dart'
          : 'is not lowerCamelCase',
    );
  }
  if (declared.isTopLevel) problems.addAll(_nullObjectProblems(name));
  if (capitalAcronym(name) case final acronym?) {
    problems.add(
      'spells the acronym `$acronym` in capitals: an acronym is a word, `loadHttpUrl`',
    );
  }
  if (declared.isPublished && RegExp('^on[A-Z]').hasMatch(name)) {
    final words = camelWords(name).skip(1).toList();
    final synonym = words.where(handlerSynonyms.containsKey).firstOrNull;
    if (synonym != null) {
      problems.add(
        'uses `$synonym`, a synonym of `${handlerSynonyms[synonym]}`, the verb in the set',
      );
    } else if (!handlerVerbs.contains(words.last) &&
        !handlerVerbs.contains(words.first) &&
        !domainHandlerVerbs.containsKey(words.last)) {
      problems.add(
        'is a handler whose verb is outside the closed set: '
        '${(handlerVerbs.toList()..sort()).map((verb) => 'on$verb').join(', ')}, '
        'and compounds built from them',
      );
    }
  }
  return problems;
}

List<String> _nullObjectProblems(String name) {
  final words = camelWords(name);
  if (words.length < 2) return const [];
  final lead = words.first;
  if (!nullObjectWords.contains(lead.toLowerCase())) return const [];
  return ['leads with `$lead`: a null object leads with `Inert`'];
}

List<String> _widgetProblems(_Widget widget, Set<String> vocabulary) {
  final problems = <String>[];
  final subject = packageSubjects[widget.package];
  if (widget.accessors.isNotEmpty) {
    if (widget.name != subject) {
      problems.add(
        'publishes an accessor over a BuildContext, which leads with the package\'s subject: '
        '`${subject ?? 'Mountaya…'}.of(context)`',
      );
    }
    for (final returned in widget.accessors) {
      if (returned == 'Mountaya' || returned == 'Mountaya?') {
        problems.add(
          'hands out a client from its accessor, and nothing below the app holds one',
        );
      }
    }
  }
  final isWidget =
      widget.superclass.endsWith('Widget') ||
      widgetBases.contains(widget.superclass);
  if (!isWidget) return problems;

  // The subject is the entity the widget's arguments accept: the longest run of the name's
  // leading words that the client and Geo publish as a type, short of the whole name.
  final words = camelWords(widget.name);
  String? claimed;
  for (var count = words.length - 1; count > 0; count -= 1) {
    final candidate = words.take(count).join();
    if (vocabulary.contains(candidate)) {
      claimed = candidate;
      break;
    }
  }
  if (claimed != null) {
    final accepts = widget.accepted.any(
      (type) => RegExp('\\b$claimed').hasMatch(type),
    );
    if (!accepts) {
      problems.add(
        'claims the subject `$claimed`, and none of its arguments accepts one: a widget\'s '
        'subject is the entity its arguments accept',
      );
    }
  }

  // A value `x` pairs with `onXChanged`, matched on type: the value may widen by a nullability
  // the widget never emits, and is never another type under the same word.
  for (final entry in widget.fields.entries) {
    final match = RegExp(r'^on([A-Z]\w*)Changed$').firstMatch(entry.key);
    if (match == null) continue;
    final word = match[1] ?? '';
    final value = '${word[0].toLowerCase()}${word.substring(1)}';
    final valueType = widget.fields[value];
    if (valueType == null || valueType.isEmpty) continue;
    final emitted = _handlerArgument(entry.value);
    if (emitted == null) continue;
    if (valueType != emitted && valueType != '$emitted?') {
      problems.add(
        'pairs `$value` (`$valueType`) with `${entry.key}` emitting `$emitted`: a controlled '
        'pair is matched on type as well as name',
      );
    }
  }
  return problems;
}

/// The type a handler's callback emits, read from `ValueChanged<T>`, `ValueSetter<T>` or
/// `void Function(T)`, or `null` where the written type says none.
String? _handlerArgument(String type) {
  final bare = type.endsWith('?') ? type.substring(0, type.length - 1) : type;
  final generic = RegExp(r'^(?:ValueChanged|ValueSetter)<(.+)>$')
      .firstMatch(bare);
  if (generic != null) return generic[1]?.trim();
  final function = RegExp(r'^void Function\((.+)\)$').firstMatch(bare);
  if (function == null) return null;
  final argument = (function[1] ?? '').trim();
  if (argument.contains(',')) return null;
  final parts = argument.split(' ');
  return parts.length > 1
      ? parts.sublist(0, parts.length - 1).join(' ')
      : argument;
}
