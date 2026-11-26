import 'package:analyzer/dart/element/element.dart';

/// Prints what [library] exports, one declaration a line, sorted by name, each type followed by
/// its public members, indented and sorted, so a change to the public API is a diff of these
/// lines (SPEC.md section 7).
///
/// A declaration annotated `@internal` is the package's own, which no consumer may name, so it is
/// left out wherever it is declared: a top-level name no public library may export anyway, and a
/// member of a published type, which Dart cannot hide behind a library and the annotation scopes
/// to its package instead.
List<String> exportedApi(LibraryElement library) {
  final lines = <String>[];
  final names = library.exportNamespace.definedNames2;
  for (final name in names.keys.toList()..sort()) {
    final element = names[name];
    if (element == null || _isInternal(element)) continue;
    // A variable's setter is printed with its getter, as the variable it is.
    if (name.endsWith('=') &&
        names.containsKey(name.substring(0, name.length - 1))) {
      continue;
    }
    lines.add(_signature(element));
    if (element is InstanceElement) lines.addAll(_members(element));
  }
  return lines;
}

/// Whether [element] is annotated `@internal`, or is a variable's accessor whose variable is.
bool _isInternal(Element element) =>
    element.metadata.hasInternal ||
    (element is PropertyAccessorElement &&
        (element.variable.metadata.hasInternal));

String _signature(Element element) {
  final text = element
      .displayString(multiline: false)
      .replaceAll(RegExp(r'\s+'), ' ');
  final where = element.library?.uri;
  // A type's own text names its kind (`final class`, `enum`, `typedef`); a function's or a
  // variable's does not, so the kind is written before it.
  final kind = switch (element) {
    InstanceElement() || TypeAliasElement() => '',
    TopLevelFunctionElement() => 'function ',
    GetterElement() => 'getter ',
    SetterElement() => 'setter ',
    TopLevelVariableElement() => 'variable ',
    _ => '${element.kind.displayName} ',
  };
  final origin = where == null || where.scheme == 'package'
      ? ''
      : '  (from $where)';
  return '$kind$text$origin';
}

List<String> _members(InstanceElement element) {
  final lines = <String>[];
  String line(String kind, Element member) =>
      '  $kind ${member.displayString(multiline: false).replaceAll(RegExp(r'\s+'), ' ')}';
  if (element is InterfaceElement && element is! EnumElement) {
    for (final constructor in element.constructors) {
      if (!constructor.isPrivate && !_isInternal(constructor)) {
        lines.add(line('constructor', constructor));
      }
    }
  }
  for (final field in element.fields) {
    if (field.isPrivate || _isInternal(field)) continue;
    if (field.isEnumConstant) {
      lines.add('  value ${field.name}');
    } else if (field.isOriginDeclaration ||
        field.isOriginDeclaringFormalParameter) {
      lines.add(line(field.isStatic ? 'static field' : 'field', field));
    }
  }
  for (final getter in element.getters) {
    if (!getter.isPrivate &&
        getter.isOriginDeclaration &&
        !_isInternal(getter)) {
      lines.add(line(getter.isStatic ? 'static getter' : 'getter', getter));
    }
  }
  for (final setter in element.setters) {
    if (!setter.isPrivate &&
        setter.isOriginDeclaration &&
        !_isInternal(setter)) {
      lines.add(line(setter.isStatic ? 'static setter' : 'setter', setter));
    }
  }
  for (final method in element.methods) {
    if (!method.isPrivate && !_isInternal(method)) {
      lines.add(line(method.isStatic ? 'static method' : 'method', method));
    }
  }
  return lines..sort();
}

/// Prints the baseline of one package: a header, then each public library's exported API.
String apiBaseline(String package, Map<String, List<String>> libraries) {
  final buffer = StringBuffer()
    ..writeln(
      '# The public API of $package, printed from the analyzer by tool/api_baseline.dart.',
    )
    ..writeln(
      '# Never edit it: after a deliberate change, `mise run api:update` rewrites it, and a',
    )
    ..writeln('# break needs the version bump SPEC.md section 10 names.');
  for (final uri in libraries.keys.toList()..sort()) {
    buffer
      ..writeln()
      ..writeln('library $uri');
    for (final line in libraries[uri] ?? const <String>[]) {
      buffer.writeln('  $line');
    }
  }
  return buffer.toString();
}
