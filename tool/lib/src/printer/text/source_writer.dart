import 'code.dart';
import 'dart_text.dart';

/// A writer that accumulates a file's lines at an indentation of two spaces a level, laying
/// each declaration out as `dart format` would at the page width.
final class SourceWriter {
  final List<String> _lines = [];
  int _indent = 0;

  /// The current indentation, in spaces.
  int get indent => _indent;

  /// Writes [text] at the current indentation, or an empty line for an empty text.
  void line([String text = '']) =>
      _lines.add(text.isEmpty ? '' : '${' ' * _indent}$text');

  /// Writes lines already laid out.
  void lines(Iterable<String> lines) => _lines.addAll(lines);

  /// Writes [text] as `///` lines at the current indentation.
  void doc(String text) => _lines.addAll(DartText.docLines(text, _indent));

  /// Writes [opening], the body one level in, and [closing].
  void block(String opening, void Function() body, {String closing = '}'}) {
    line(opening);
    nested(body);
    line(closing);
  }

  /// Writes a type's opening line, `head clause {`, the clause (` implements A, B` or
  /// ` extends B`) on a line of its own, four spaces in, where the whole does not fit.
  void header(String head, String clause, void Function() body) {
    if (clause.isEmpty ||
        _indent + head.length + clause.length + 2 <= DartText.width) {
      block('$head$clause {', body);
      return;
    }
    line(head);
    block('   $clause {', body);
  }

  /// Writes a method with a block body: its signature, laid out as [signature] lays one out,
  /// then [body] one level in and the closing brace.
  void method(String head, List<String> parameters, void Function() body) {
    signature(head, parameters, end: ' {');
    nested(body);
    line('}');
  }

  /// Writes a field, `final Type name;`, the type on lines of its own, split inside its angle
  /// brackets where it does not fit either, where the whole does not fit.
  void field(String type, String name, {String modifiers = 'final '}) {
    final whole = '$modifiers$type $name;';
    if (_indent + whole.length <= DartText.width) {
      line(whole);
      return;
    }
    _lines.addAll(layout(Generic.parse(type), _indent, lead: modifiers));
    line('$name;');
  }

  /// Writes one arm of a switch expression, `pattern => body,`: on one line where it fits, the
  /// body hugging the `=>` where its first line fits there, and otherwise on the next line, two
  /// spaces in.
  void arm(String pattern, Code body) {
    final pad = ' ' * _indent;
    final whole = '$pad$pattern => ${body.flat},';
    if (!body.mustSplit && whole.length <= DartText.width) {
      _lines.add(whole);
      return;
    }
    final hugged = layout(body, _indent, lead: '$pattern => ', trail: ',');
    if (hugged.first.length <= DartText.width) {
      _lines.addAll(hugged);
      return;
    }
    _lines
      ..add('$pad$pattern =>')
      ..addAll(layout(body, _indent + 2, trail: ','));
  }

  /// Runs [body] one level in.
  void nested(void Function() body) {
    _indent += 2;
    body();
    _indent -= 2;
  }

  /// Writes [code] as a statement: after [lead], before [trail].
  void statement(Code code, {String lead = '', String trail = ';'}) =>
      _lines.addAll(layout(code, _indent, lead: lead, trail: trail));

  /// Writes a declaration with an expression body, `head => body;`, or with no body where [body]
  /// is null, `head;`: [parameters] in parentheses after [head], in braces where [named], split
  /// one to a line where the signature does not fit, and the return type on a line of its own
  /// where even the name does not and [head] holds one.
  ///
  /// A getter takes `null` [parameters], and is written with no parentheses. [isAsync] marks the
  /// body `async`, so what it throws while it is evaluated reaches the caller through the future
  /// it answers rather than out of the call.
  void signature(
    String head,
    List<String>? parameters, {
    bool named = false,
    Code? body,
    String end = ';',
    bool returnType = true,
    bool isAsync = false,
  }) {
    final marker = isAsync ? ' async' : '';
    if (parameters == null) {
      if (body == null) {
        line('$head$end');
      } else {
        _lines.addAll(_arrow('$head$marker', body));
      }
      return;
    }
    final braces = named && parameters.isNotEmpty;
    final open = braces ? '({' : '(';
    final close = braces ? '})' : ')';
    final pad = ' ' * _indent;
    final flat = '$head$open${parameters.join(', ')}$close';
    if (body == null) {
      if (_indent + flat.length + end.length <= DartText.width ||
          parameters.isEmpty) {
        line('$flat$end');
        return;
      }
    } else {
      final attempt = _arrow('$flat$marker', body);
      if (attempt.first.length <= DartText.width || parameters.isEmpty) {
        _lines.addAll(attempt);
        return;
      }
    }
    final opening = '$head$open';
    final split = returnType ? _returnTypeEnd(head) : -1;
    if (split > 0 && _indent + opening.length > DartText.width) {
      final type = head.substring(0, split);
      _lines.addAll(layout(Generic.parse(type), _indent));
      final name = head.substring(split + 1);
      final named = '$name$open${parameters.join(', ')}$close';
      if (body == null) {
        if (_indent + named.length + end.length <= DartText.width) {
          line('$named$end');
          return;
        }
      } else {
        final attempt = _arrow('$named$marker', body);
        if (attempt.first.length <= DartText.width) {
          _lines.addAll(attempt);
          return;
        }
      }
      line('$name$open');
    } else {
      line(opening);
    }
    for (final parameter in parameters) {
      final whole = '  $parameter,';
      final assigned = parameter.indexOf(' = ');
      if (_indent + whole.length > DartText.width && assigned > 0) {
        line('  ${parameter.substring(0, assigned)} =');
        line('      ${parameter.substring(assigned + 3)},');
      } else {
        line(whole);
      }
    }
    if (body == null) {
      line('$close$end');
    } else {
      _lines.addAll(_arrow('$close$marker', body, padded: pad));
    }
  }

  /// Writes `head = value;`: on one line where it fits, the value hugging the `=` where its
  /// first line fits there, and otherwise whichever of the hug, a break after the `=` with the
  /// value four spaces in, and a break before the declared name leaves least past the page
  /// width, as `dart format` chooses; a collection literal is never moved after the `=`.
  void assignment(String head, Code value, {String end = ';'}) =>
      _lines.addAll(_assigned(head, value, end, typeSplit: true));

  List<String> _assigned(
    String head,
    Code value,
    String end, {
    required bool typeSplit,
  }) {
    final pad = ' ' * _indent;
    final whole = '$pad$head = ${value.flat}$end';
    if (!value.mustSplit && whole.length <= DartText.width) return [whole];
    final candidates = <List<String>>[];
    if (value.blockLike && value.splits) {
      final hugged = layout(value, _indent, lead: '$head = ', trail: end);
      if (hugged.first.length <= DartText.width) return hugged;
      candidates.add(hugged);
    }
    if (value is! Collection || !value.splits) {
      candidates.add([
        '$pad$head =',
        ...layout(value, _indent + 4, trail: end),
      ]);
    }
    final name = head.lastIndexOf(' ');
    if (typeSplit && name > 0) {
      candidates.add([
        '$pad${head.substring(0, name)}',
        ..._assigned(head.substring(name + 1), value, end, typeSplit: false),
      ]);
    }
    var best = candidates.first;
    for (final candidate in candidates.skip(1)) {
      if (_overflow(candidate) < _overflow(best)) best = candidate;
    }
    return best;
  }

  static int _overflow(List<String> lines) =>
      [for (final line in lines) ...line.split('\n')].fold(
        0,
        (sum, line) =>
            sum +
            (line.length > DartText.width ? line.length - DartText.width : 0),
      );

  List<String> _arrow(String head, Code body, {String? padded}) {
    final pad = padded ?? ' ' * _indent;
    final whole = '$pad$head => ${body.flat};';
    if (!body.mustSplit && (whole.length <= DartText.width || !body.splits)) {
      if (whole.length <= DartText.width ||
          '$pad$head =>'.length > DartText.width) {
        return [whole];
      }
      return ['$pad$head =>', '$pad    ${body.flat};'];
    }
    final next = '$pad    ${body.flat};';
    if ((body is Call || body is Chain) &&
        !body.mustSplit &&
        next.length <= DartText.width) {
      return ['$pad$head =>', next];
    }
    if (body.blockLike) {
      final hugged = layout(body, _indent, lead: '$head => ', trail: ';');
      if (hugged.first.length <= DartText.width) return hugged;
      return ['$pad$head =>', ...layout(body, _indent + 4, trail: ';')];
    }
    if (body case Chain(:final operator, :final operands)) {
      return [
        '$pad$head =>',
        for (var i = 0; i < operands.length; i++)
          ...layout(
            operands[i],
            _indent + 4,
            trail: i == operands.length - 1 ? ';' : ' $operator',
          ),
      ];
    }
    return ['$pad$head =>', ...layout(body, _indent + 4, trail: ';')];
  }

  /// Where the return type ends in a head `ReturnType name`, or -1 where it holds none: the last
  /// space outside angle brackets.
  static int _returnTypeEnd(String head) {
    var depth = 0;
    var found = -1;
    for (var i = 0; i < head.length; i++) {
      final char = head[i];
      if (char == '<') depth++;
      if (char == '>') depth--;
      if (char == ' ' && depth == 0) found = i;
    }
    return found;
  }

  /// The file: the lines joined, one newline at the end, and never two blank lines in a row.
  String get text {
    final kept = <String>[];
    for (final line in _lines) {
      if (line.isEmpty && (kept.isEmpty || kept.last.isEmpty)) continue;
      kept.add(line);
    }
    while (kept.isNotEmpty && kept.last.isEmpty) {
      kept.removeLast();
    }
    return '${kept.join('\n')}\n';
  }
}
