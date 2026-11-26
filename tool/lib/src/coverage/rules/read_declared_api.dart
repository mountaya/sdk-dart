import '../contracts/declared_api.dart';

/// Reads what the API [baselines] declare, each the text `tool/api_baseline.dart` prints into
/// `tool/api/<package>.txt`: a declaration a line under each `library`, indented two spaces,
/// and each type's members under it, indented four.
DeclaredApi readDeclaredApi(Iterable<String> baselines) {
  final types = <DeclaredType>[];
  final functions = <String>{};
  for (final baseline in baselines) {
    ({String name, String kind, String? aliasOf})? open;
    var members = <String>{};
    void close(({String name, String kind, String? aliasOf})? type) {
      if (type == null) return;
      types.add(
        DeclaredType(
          name: type.name,
          kind: type.kind,
          members: members,
          aliasOf: type.aliasOf,
        ),
      );
    }

    for (final line in baseline.split('\n')) {
      if (line.startsWith('    ')) {
        if (open != null) {
          if (memberName(line.substring(4)) case final name?) {
            members.add(name);
          }
        }
        continue;
      }
      close(open);
      open = null;
      members = <String>{};
      if (!line.startsWith('  ')) continue;
      final declaration = line.substring(2);
      if (typeDeclaration(declaration) case final type?) {
        open = type;
      } else if (topLevelName(declaration) case final name?) {
        functions.add(name);
      }
    }
    close(open);
  }
  return DeclaredApi(types: types, functions: functions);
}

final _typeDeclaration = RegExp(
  r'^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*'
  r'(class|enum|mixin|extension type|extension|typedef)\s+([A-Za-z_$][\w$]*)',
);

final _aliasTarget = RegExp(r'=\s*([A-Za-z_$][\w$]*)(?:<.*>)?\??$');

/// The type a top-level line of a baseline declares, with its kind and, for a typedef naming a
/// type, that type; `null` where the line declares no type.
({String name, String kind, String? aliasOf})? typeDeclaration(String line) {
  final match = _typeDeclaration.firstMatch(line);
  if (match == null) return null;
  final kind = match[1] ?? '';
  String? aliasOf;
  if (kind == 'typedef' && !line.contains(' Function(')) {
    aliasOf = _aliasTarget.firstMatch(line)?[1];
  }
  return (name: match[2] ?? '', kind: kind, aliasOf: aliasOf);
}

/// The name a top-level line of a baseline declares where it is a function, a constant or a
/// variable; `null` for any other line.
String? topLevelName(String line) => switch (_split(line)) {
  ('function', final rest) => signatureName(rest),
  ('getter', final rest) => _getterName(rest),
  ('setter', final rest) => _setterName(rest),
  ('variable', final rest) => _lastWord(rest),
  _ => null,
};

/// The name a member line of a baseline declares, a named constructor by the name after its
/// dot; `null` for the unnamed constructor and for a line it cannot read.
String? memberName(String line) {
  var (kind, rest) = _split(line);
  if (kind == 'static') (kind, rest) = _split(rest);
  return switch (kind) {
    'constructor' => switch (signatureName(rest)) {
      final name? when name.contains('.') => name.substring(
        name.lastIndexOf('.') + 1,
      ),
      _ => null,
    },
    'field' => _lastWord(rest),
    'getter' => _getterName(rest),
    'setter' => _setterName(rest),
    'method' => signatureName(rest),
    'value' => rest.trim(),
    _ => null,
  };
}

/// The name of the function or method whose display [signature] is `<return type> <name>`
/// followed by its type parameters and its parameter list, which is the last parenthesised
/// group of the text.
String? signatureName(String signature) {
  final text = signature.trimRight();
  if (!text.endsWith(')')) return null;
  var depth = 0;
  var start = -1;
  for (var index = text.length - 1; index >= 0; index -= 1) {
    final character = text[index];
    if (character == ')') {
      depth += 1;
    } else if (character == '(') {
      depth -= 1;
      if (depth == 0) {
        start = index;
        break;
      }
    }
  }
  if (start <= 0) return null;
  var head = text.substring(0, start).trimRight();
  if (head.endsWith('>')) {
    var angles = 0;
    for (var index = head.length - 1; index >= 0; index -= 1) {
      if (head[index] == '>') {
        angles += 1;
      } else if (head[index] == '<') {
        angles -= 1;
        if (angles == 0) {
          head = head.substring(0, index).trimRight();
          break;
        }
      }
    }
  }
  return _lastWord(head);
}

(String, String) _split(String line) {
  final space = line.indexOf(' ');
  return space < 0
      ? (line, '')
      : (line.substring(0, space), line.substring(space + 1));
}

String? _getterName(String rest) =>
    RegExp(r'(?:^|\s)get\s+([^\s(]+)$').firstMatch(rest.trimRight())?[1];

String? _setterName(String rest) =>
    RegExp(r'(?:^|\s)set\s+([^\s(]+)\(').firstMatch(rest)?[1];

String? _lastWord(String text) {
  final trimmed = text.trimRight();
  if (trimmed.isEmpty) return null;
  final space = trimmed.lastIndexOf(' ');
  return space < 0 ? trimmed : trimmed.substring(space + 1);
}
