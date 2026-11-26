import 'dart_text.dart';

/// An expression the printer lays out as `dart format` would at the page width: on one line
/// where it fits, and otherwise split at its argument lists and collection literals, one element
/// to a line with a trailing comma, a sole collection argument hugging its call's parentheses.
sealed class Code {
  const Code();

  /// The expression on one line.
  String get flat;

  /// Whether a line holding the expression can be broken inside it.
  bool get splits;

  /// Whether the expression is a call or a collection literal, which a `=>`, an assignment or a
  /// `return` keeps on its own line when it splits.
  bool get blockLike => false;

  /// Whether a line cannot hold the expression whatever its width: a collection literal holding
  /// another that is not empty is always split, as `dart format` splits it.
  bool get mustSplit => false;
}

bool _holdsCollection(Code code) => switch (code) {
  Collection(:final elements) => elements.isNotEmpty,
  Named(:final value) => _holdsCollection(value),
  Lead(:final code) => _holdsCollection(code),
  _ => false,
};

/// Text that is never split.
final class Atom extends Code {
  /// [text], whole.
  const Atom(this.text);

  /// The source the atom prints, kept on one line.
  final String text;

  @override
  String get flat => text;

  @override
  bool get splits => false;
}

/// A call or an instance creation: `callee(arguments)`.
final class Call extends Code {
  /// A call of [callee] with [arguments].
  const Call(this.callee, this.arguments);

  /// What is called, with any type arguments.
  final String callee;

  /// The arguments, a [Named] for a named one.
  final List<Code> arguments;

  @override
  String get flat =>
      '$callee(${arguments.map((argument) => argument.flat).join(', ')})';

  @override
  bool get splits => arguments.isNotEmpty;

  @override
  bool get blockLike => true;

  @override
  bool get mustSplit => arguments.any((argument) => argument.mustSplit);
}

/// A named argument or a map entry: `label: value`.
final class Named extends Code {
  /// [value] under [label].
  const Named(this.label, this.value);

  /// The name, or the map key's source.
  final String label;

  /// The code printed after the name and its colon.
  final Code value;

  @override
  String get flat => '$label: ${value.flat}';

  @override
  bool get splits => true;

  @override
  bool get mustSplit => value.mustSplit;
}

/// A collection literal: `[...]`, `{...}`, or one with a [prefix] such as `const ` or type
/// arguments.
final class Collection extends Code {
  /// A literal of [elements] between [open] and [close].
  const Collection(this.open, this.close, this.elements, {this.prefix = ''});

  /// A list literal.
  const Collection.list(List<Code> elements, {String prefix = ''})
    : this('[', ']', elements, prefix: prefix);

  /// A map or set literal.
  const Collection.braces(List<Code> elements, {String prefix = ''})
    : this('{', '}', elements, prefix: prefix);

  /// The opening bracket.
  final String open;

  /// The closing bracket.
  final String close;

  /// The code of each element, in the order they are printed.
  final List<Code> elements;

  /// What precedes the opening bracket.
  final String prefix;

  @override
  String get flat =>
      '$prefix$open${elements.map((element) => element.flat).join(', ')}$close';

  @override
  bool get splits => elements.isNotEmpty;

  @override
  bool get blockLike => true;

  @override
  bool get mustSplit =>
      elements.any((element) => element.mustSplit || _holdsCollection(element));
}

/// An expression after fixed text that stays on its line: `?value`, a `for` or an `if` element's
/// head, or an operator.
final class Lead extends Code {
  /// [code] after [lead].
  const Lead(this.lead, this.code);

  /// The fixed text.
  final String lead;

  /// The expression.
  final Code code;

  @override
  String get flat => '$lead${code.flat}';

  @override
  bool get splits => breaksAfterLead || code.splits;

  /// Whether the lead is an `if` or a `for` element's head, after which the element breaks, its
  /// body two spaces in.
  bool get breaksAfterLead =>
      lead.startsWith('if (') || lead.startsWith('for (');

  @override
  bool get blockLike => !breaksAfterLead && code.blockLike;

  @override
  bool get mustSplit => code.mustSplit;
}

/// A function literal with an expression body: `(parameters) => body`.
final class Closure extends Code {
  /// A function of [parameters] answering [body].
  const Closure(this.parameters, this.body);

  /// The parameter list, parentheses included.
  final String parameters;

  /// The code the closure answers with, after its arrow.
  final Code body;

  @override
  String get flat => '$parameters => ${body.flat}';

  @override
  bool get splits => true;

  @override
  bool get mustSplit => body.mustSplit;
}

/// Operands joined by one binary operator, which split one to a line, the operator ending each
/// line but the last.
final class Chain extends Code {
  /// [operands] joined by [operator].
  const Chain(this.operator, this.operands);

  /// The operator, `&&` or `+`.
  final String operator;

  /// The operands, in order.
  final List<Code> operands;

  @override
  String get flat =>
      operands.map((operand) => operand.flat).join(' $operator ');

  @override
  bool get splits => operands.length > 1;

  @override
  bool get mustSplit => operands.any((operand) => operand.mustSplit);
}

/// An expression in parentheses, which splits inside them as the expression splits: `(a && b)`.
final class Grouped extends Code {
  /// [code] in parentheses.
  const Grouped(this.code);

  /// The expression.
  final Code code;

  @override
  String get flat => '(${code.flat})';

  @override
  bool get splits => code.splits;

  @override
  bool get mustSplit => code.mustSplit;
}

/// The body of an `==`, [comparisons] joined by `&&` after an identity check, so a value compared
/// with itself is equal before any field is read: `identical(this, other) || (other is T && …)`,
/// where [identical] is `identical` as the file spells it.
Code identityFirst(String identical, List<Code> comparisons) => Chain('||', [
  Atom('$identical(this, other)'),
  if (comparisons.length == 1) comparisons.single,
  if (comparisons.length > 1) Grouped(Chain('&&', comparisons)),
]);

/// A type, `Name<Arguments>?`, which splits inside its angle brackets one argument to a line.
final class Generic extends Code {
  /// [name] of [arguments], followed by [suffix].
  const Generic(this.name, this.arguments, {this.suffix = ''});

  /// Reads a type as Dart spells it.
  factory Generic.parse(String type) {
    var at = 0;
    Generic read() {
      final start = at;
      while (at < type.length && !'<>,'.contains(type[at])) {
        at++;
      }
      final name = type.substring(start, at).trim();
      final arguments = <Code>[];
      if (at < type.length && type[at] == '<') {
        at++;
        while (true) {
          arguments.add(read());
          if (at < type.length && type[at] == ',') {
            at++;
            continue;
          }
          at++;
          break;
        }
      }
      var suffix = '';
      while (at < type.length && type[at] == '?') {
        suffix += '?';
        at++;
      }
      return Generic(name, arguments, suffix: suffix);
    }

    return read();
  }

  /// The type's name.
  final String name;

  /// Its type arguments.
  final List<Code> arguments;

  /// A `?`, where the type admits null.
  final String suffix;

  @override
  String get flat => arguments.isEmpty
      ? '$name$suffix'
      : '$name<${arguments.map((argument) => argument.flat).join(', ')}>$suffix';

  @override
  bool get splits => arguments.isNotEmpty;
}

/// An expression followed by fixed text that stays on its last line: a method called on it.
final class Suffixed extends Code {
  /// [code] before [suffix].
  const Suffixed(this.code, this.suffix);

  /// The expression.
  final Code code;

  /// The fixed text.
  final String suffix;

  @override
  String get flat => '${code.flat}$suffix';

  @override
  bool get splits => code.splits;

  @override
  bool get blockLike => code.blockLike;

  @override
  bool get mustSplit => code.mustSplit;
}

/// Lays [code] out at [indent], after [lead] on its first line and before [trail] on its last.
List<String> layout(
  Code code,
  int indent, {
  String lead = '',
  String trail = '',
}) {
  final pad = ' ' * indent;
  final flat = '$lead${code.flat}$trail';
  if (!code.mustSplit &&
      (indent + flat.length <= DartText.width || !code.splits)) {
    return ['$pad$flat'];
  }
  switch (code) {
    case Atom():
      return ['$pad$flat'];
    case Call(:final callee, :final arguments):
      if (arguments case [final Collection only] when only.splits) {
        return layout(only, indent, lead: '$lead$callee(', trail: ')$trail');
      }
      if (arguments case [...final others, final Collection last]
          when last.splits &&
              others.every(
                (other) => !other.mustSplit && !_holdsCollection(other),
              )) {
        final head =
            '$lead$callee(${others.map((other) => '${other.flat}, ').join()}';
        final hugged = layout(last, indent, lead: head, trail: ')$trail');
        if (hugged.first.length <= DartText.width) return hugged;
      }
      return [
        '$pad$lead$callee(',
        for (final argument in arguments)
          ...layout(argument, indent + 2, trail: ','),
        '$pad)$trail',
      ];
    case Collection(:final open, :final close, :final elements, :final prefix):
      return [
        '$pad$lead$prefix$open',
        for (final element in elements)
          ...layout(element, indent + 2, trail: ','),
        '$pad$close$trail',
      ];
    case Named(:final label, :final value):
      if (value.blockLike || value is Closure || value.flat.contains('\n')) {
        return layout(value, indent, lead: '$lead$label: ', trail: trail);
      }
      return ['$pad$lead$label:', ...layout(value, indent + 4, trail: trail)];
    case Lead(lead: final head, :final code, :final breaksAfterLead):
      if (breaksAfterLead) {
        return [
          '$pad$lead${head.trimRight()}',
          ...layout(code, indent + 2, trail: trail),
        ];
      }
      return layout(code, indent, lead: '$lead$head', trail: trail);
    case Closure(:final parameters, :final body):
      final next = '$pad    ${body.flat}$trail';
      if (body is! Collection &&
          !body.mustSplit &&
          next.length <= DartText.width) {
        return ['$pad$lead$parameters =>', next];
      }
      if (body.blockLike) {
        final hugged = layout(
          body,
          indent,
          lead: '$lead$parameters => ',
          trail: trail,
        );
        if (hugged.first.length <= DartText.width) return hugged;
      }
      return [
        '$pad$lead$parameters =>',
        ...layout(body, indent + 4, trail: trail),
      ];
    case Chain(:final operator, :final operands):
      final lines = <String>[];
      for (var i = 0; i < operands.length; i++) {
        final last = i == operands.length - 1;
        lines.addAll(
          layout(
            operands[i],
            i == 0 ? indent : indent + 4,
            lead: i == 0 ? lead : '',
            trail: last ? trail : ' $operator',
          ),
        );
      }
      return lines;
    case Grouped(:final code):
      return layout(code, indent, lead: '$lead(', trail: ')$trail');
    case Suffixed(:final code, :final suffix):
      return layout(code, indent, lead: lead, trail: '$suffix$trail');
    case Generic(:final name, :final arguments, :final suffix):
      return [
        '$pad$lead$name<',
        for (var i = 0; i < arguments.length; i++)
          ...layout(
            arguments[i],
            indent + 2,
            trail: i == arguments.length - 1 ? '' : ',',
          ),
        '$pad>$suffix$trail',
      ];
  }
}
