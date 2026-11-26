import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'trim_white_space.dart';

/// How many arrays deep a label may nest and still be relabelled, the read of
/// the name counted as one.
///
/// A label a designer writes is a few levels deep; one a stored style nests by
/// the thousand is left alone, so the walk, which reads a level per call, never
/// ends on the runtime's stack.
const int maxLabelDepth = 64;

/// The `text-field` a symbol layer of a map takes to label in [language], the
/// map's label language, the label [textField] as the style writes it
/// relabelled, or `null` where the layer is left as it is
/// (`geo.style.label-relabel`).
///
/// A read of a name field, `name` or a variant of it (`name:fr`, `name:latin`,
/// `name_en`) by a `get` or a legacy `{token}`, reads `['coalesce', ['get',
/// 'name:{language}'], ['get', 'name']]`: the language's name, falling back to
/// the default one, so a feature with no translation still draws a name. The
/// rest of the label stays: a token string is written as the `concat` that
/// says the same thing, an expression keeps its shape, and each branch of a
/// `case`, a `match` and a `step` says the name where it read one, the
/// decisions left as written. `coalesce`, `concat`, `downcase`, `format`, the
/// result of a `let`, `string`, `to-string` and `upcase` are walked through; a
/// `format` keeps each section's options.
///
/// A row, what a token string, a `concat` or a `format` sets side by side, says
/// the name once: name variants joined by nothing but white space read as one
/// name, the white space going with the second, and a row of nothing but names
/// and white space is the name alone. Where nothing and a string differ (an
/// operand of `coalesce` or of a text operator, a branch under a row) the name
/// standing for a row is a `concat` of one, since a row is a string for a
/// feature that holds no name.
///
/// `null`, the layer left as it is, where the label reads no name field; where
/// it reads one under an operator the walk does not rewrite (`slice`, a binding
/// of a `let`, a legacy function that is not the name alone at every stop);
/// where a row holds the name more than once beside another field or beside
/// constant text that is not white space (`'{name} ({name:en})'`), since
/// localized one by one each read would say one name twice and the name alone
/// would drop text; where the label nests more than [maxLabelDepth] arrays
/// deep; and where the label already reads the language, so a second call
/// writes nothing.
///
/// The label is JSON as `dart:convert` decodes it: a `String`, a `num`, a
/// `bool`, a `List<Object?>` or a `Map<String, Object?>`.
Object? relabelTextField(Object? textField, rest_schema.Language language) {
  if (textField == null) return null;
  if (textField is List<Object?> && _nestsPast(textField, maxLabelDepth)) {
    return null;
  }
  final walk = _LabelWalk(language);
  final label = switch (textField) {
    final String text => walk.tokens(text),
    final List<Object?> expression => walk.output(expression, _Place.label),
    final Map<Object?, Object?> function => walk.function(function),
    _ => walk.part(textField),
  };
  if (!label.hasName || label.isUnreadable || label.isUnfolded) return null;
  return _sameLabel(label.value, textField) ? null : label.value;
}

/// Where a node of a label stands, by what the style makes of nothing there:
/// the label itself and the outputs drawn in its place, a part of a row, which
/// writes nothing for nothing, or an operand, where nothing and a string
/// differ.
enum _Place {
  label,
  row,
  operand;

  /// Where the outputs of a branch standing here stand.
  _Place get branch => this == _Place.label ? _Place.label : _Place.operand;
}

/// One node of a label as the walk reads it: whether it draws the localized
/// name, another field, or constant text that is not white space; whether it
/// is the name itself and nothing more; whether it is a row whose names fold
/// into no single one; whether it reads a name in a form the walk does not
/// rewrite; and the node as the relabelled label states it.
///
/// It keeps Dart's identity equality, so a format's options are keyed by the
/// very part they belong to.
final class _LabelPart {
  _LabelPart(
    this.value, {
    this.hasName = false,
    this.hasOther = false,
    this.hasText = false,
    this.isName = false,
    this.isUnfolded = false,
    this.isUnreadable = false,
  });

  final Object? value;
  final bool hasName;
  final bool hasOther;
  final bool hasText;
  final bool isName;
  final bool isUnfolded;
  final bool isUnreadable;

  /// The part with the flags named changed, its value, its name and whether it
  /// is one kept.
  _LabelPart copy({
    bool? hasText,
    bool? hasOther,
    bool? isUnfolded,
    bool? isUnreadable,
  }) => _LabelPart(
    value,
    hasName: hasName,
    hasOther: hasOther ?? this.hasOther,
    hasText: hasText ?? this.hasText,
    isName: isName,
    isUnfolded: isUnfolded ?? this.isUnfolded,
    isUnreadable: isUnreadable ?? this.isUnreadable,
  );
}

/// The operators whose operands are text the label draws, each walked where
/// nothing and a string differ.
const Set<String> _textOperators = {
  'downcase',
  'string',
  'to-string',
  'upcase',
};

/// The operators that draw one of several outputs.
const Set<String> _branchOperators = {'case', 'match', 'step'};

/// A feature property that holds a name: `name` and its variants, `name:fr`,
/// `name:latin`, `name_en`, matched whole, so `place_name` is another field.
///
/// The variant is any run of characters but the line terminators, as an
/// ECMAScript `.` reads one, so one pattern means one field in every SDK.
final RegExp _nameField = RegExp('^name(?:[:_][^\\n\\r\\u2028\\u2029]+)?\$');

/// Whether [field] names a name field.
bool _isNameField(String field) => _nameField.hasMatch(field);

/// Whether [value] is a constant the label draws as text: a string not white
/// space alone, a number or a boolean.
bool _isDrawnText(Object? value) => switch (value) {
  final String text => trimWhiteSpace(text).isNotEmpty,
  num() || bool() => true,
  _ => false,
};

/// Whether the value a `literal` states is drawn as text: a constant
/// [_isDrawnText] reads so, an array or an object.
bool _isDrawnLiteral(Object? value) =>
    value is List<Object?> ||
    value is Map<Object?, Object?> ||
    _isDrawnText(value);

/// Whether [node] reads a name field off the feature: `['get', 'name:latin']`.
bool _isNameRead(Object? node) =>
    node is List<Object?> &&
    node.length == 2 &&
    node[0] == 'get' &&
    node[1] is String &&
    _isNameField(node[1] as String);

/// Whether [node] reads a name field anywhere inside it, through arrays.
bool _readsName(Object? node) =>
    node is List<Object?> && (_isNameRead(node) || node.any(_readsName));

/// The operator [node] opens with, or `null` where it states none.
String? _operatorOf(List<Object?> node) =>
    switch (node.isEmpty ? null : node.first) {
      final String name => name,
      _ => null,
    };

/// An expression of [operator] over [values].
List<Object?> _row(String operator, List<Object?> values) => [
  operator,
  ...values,
];

/// The walk over one label, for one language.
final class _LabelWalk {
  _LabelWalk(rest_schema.Language language)
    : _localized = [
        'coalesce',
        ['get', 'name:$language'],
        ['get', 'name'],
      ];

  final List<Object?> _localized;

  /// The localized name, a new part each time it is stated.
  _LabelPart name() => _LabelPart(_localized, hasName: true, isName: true);

  /// A node that is not a name, built over the parts [under] it.
  _LabelPart part(Object? value, [List<_LabelPart> under = const []]) =>
      _LabelPart(
        value,
        hasName: under.any((part) => part.hasName),
        hasOther: under.any((part) => part.hasOther),
        hasText: under.any((part) => part.hasText) || _isDrawnText(value),
        isUnfolded: under.any((part) => part.isUnfolded),
        isUnreadable: under.any((part) => part.isUnreadable),
      );

  _LabelPart _other(Object? value) => part(value).copy(hasOther: true);

  _LabelPart _unreadable(Object? value) => part(value).copy(isUnreadable: true);

  _LabelPart _unfolded(Object? value, List<_LabelPart> under) =>
      part(value, under).copy(isUnfolded: true);

  /// The names a row prints side by side folded into one, or `null` for a row
  /// that still holds the name more than once: two names with nothing but
  /// white space between them read as the first.
  List<_LabelPart>? _joinedNames(List<_LabelPart> parts) {
    final folded = <_LabelPart>[];
    var text = <_LabelPart>[];
    _LabelPart? before;
    for (final part in parts) {
      if (part.value is String && !part.hasName) {
        text.add(part);
        continue;
      }
      final isSameName =
          part.isName &&
          (before?.isName ?? false) &&
          text.every((held) => trimWhiteSpace(held.value as String).isEmpty);
      if (!isSameName) {
        folded
          ..addAll(text)
          ..add(part);
        before = part;
      }
      text = <_LabelPart>[];
    }
    folded.addAll(text);
    return folded.where((part) => part.hasName).length > 1 ? null : folded;
  }

  /// Whether a row draws nothing but names and white space, each read in a form
  /// the walk rewrites.
  bool _isNamesAlone(List<_LabelPart> parts) => parts.every(
    (part) => !part.hasOther && !part.hasText && !part.isUnreadable,
  );

  /// [parts] as one row: the name alone where that is all they come to.
  _LabelPart _concat(List<_LabelPart> parts, _Place place) {
    final folded = _joinedNames(parts);
    if (folded == null && !_isNamesAlone(parts)) {
      return _unfolded(_row('concat', [for (final p in parts) p.value]), parts);
    }
    final stated = folded ?? [name()];
    if (stated.length != 1 || !stated.single.isName) {
      return part(_row('concat', [for (final p in stated) p.value]), stated);
    }
    final only = stated.single;
    return place == _Place.operand
        ? part(_row('concat', [only.value]), [only])
        : only;
  }

  /// A legacy token string: each `{field}` a read, each stretch of text itself.
  ///
  /// A field is named in one character or more, so empty braces are text.
  _LabelPart tokens(String text) {
    final parts = <_LabelPart>[];
    var from = 0;
    var at = 0;
    while (at < text.length) {
      if (text.codeUnitAt(at) != 0x7b) {
        at += 1;
        continue;
      }
      var end = at + 1;
      while (end < text.length &&
          text.codeUnitAt(end) != 0x7b &&
          text.codeUnitAt(end) != 0x7d) {
        end += 1;
      }
      if (end >= text.length || text.codeUnitAt(end) != 0x7d || end == at + 1) {
        at += 1;
        continue;
      }
      parts.add(part(text.substring(from, at)));
      final field = text.substring(at + 1, end);
      parts.add(_isNameField(field) ? name() : _other(_row('get', [field])));
      from = end + 1;
      at = end + 1;
    }
    parts.add(part(text.substring(from)));
    return _concat([
      for (final part in parts)
        if (part.value != '') part,
    ], _Place.label);
  }

  /// A `format`, whose arguments are sections: a text, then the options it is
  /// drawn with where it states any.
  _LabelPart _format(List<Object?> sections) {
    final options = Map<_LabelPart, Object?>.identity();
    final parts = <_LabelPart>[];
    for (final argument in sections) {
      final last = parts.isEmpty ? null : parts.last;
      if (argument is Map<Object?, Object?> &&
          last != null &&
          !options.containsKey(last)) {
        options[last] = argument;
      } else {
        parts.add(output(argument, _Place.row));
      }
    }

    List<Object?> stated(_LabelPart part) => [
      part.value,
      if (options.containsKey(part)) options[part],
    ];

    final folded = _joinedNames(parts);
    if (folded != null) {
      return part(
        _row('format', [for (final p in folded) ...stated(p)]),
        folded,
      );
    }
    if (!_isNamesAlone(parts)) {
      return _unfolded(
        _row('format', [for (final p in parts) ...stated(p)]),
        parts,
      );
    }
    final named = name();
    for (final first in parts) {
      if (!first.hasName) continue;
      if (options.containsKey(first)) options[named] = options[first];
      break;
    }
    return part(_row('format', stated(named)), [named]);
  }

  /// The outputs of a branch walked, its decisions left as written.
  _LabelPart _branches(String operator, List<Object?> operands, _Place place) {
    final last = operands.length - 1;
    final outputs = <_LabelPart>[];
    final stated = <Object?>[];
    for (var index = 0; index < operands.length; index++) {
      final operand = operands[index];
      final isOutput = operator == 'match'
          ? index == last || (index > 0 && index.isEven)
          : index.isOdd || (operator == 'case' && index == last);
      if (!isOutput) {
        stated.add(operand);
        continue;
      }
      final walked = output(operand, place.branch);
      outputs.add(walked);
      stated.add(walked.value);
    }
    return part(_row(operator, stated), outputs);
  }

  /// A `let`: its result walked, its bindings as written, and a name a binding
  /// reads unreadable.
  _LabelPart _result(List<Object?> operands, _Place place) {
    final bindings = operands.sublist(0, operands.length - 1);
    if (bindings.any(_readsName)) return _unreadable(_row('let', operands));
    final result = output(operands.last, place.branch);
    return part(_row('let', [...bindings, result.value]), [result]);
  }

  /// One node whose value the label draws, standing at [place].
  _LabelPart output(Object? node, _Place place) {
    if (node is! List<Object?>) return part(node);
    if (_isNameRead(node)) return name();
    final operator = _operatorOf(node);
    if (operator == null) return part(node);
    final operands = node.sublist(1);
    if (operator == 'literal') {
      return part(node).copy(
        hasText: _isDrawnLiteral(operands.isEmpty ? null : operands.first),
      );
    }
    if (operator == 'concat') {
      return _concat([
        for (final operand in operands) output(operand, _Place.row),
      ], place);
    }
    if (operator == 'coalesce') {
      final walked = [
        for (final operand in operands) output(operand, _Place.operand),
      ];
      final parts = [
        for (var index = 0; index < walked.length; index++)
          if (!(walked[index].isName && index > 0 && walked[index - 1].isName))
            walked[index],
      ];
      if (parts.length == 1 && parts.single.isName) return parts.single;
      return part(_row('coalesce', [for (final p in parts) p.value]), parts);
    }
    if (operator == 'format') return _format(operands);
    if (_branchOperators.contains(operator)) {
      return _branches(operator, operands, place);
    }
    if (operator == 'let' && operands.isNotEmpty) {
      return _result(operands, place);
    }
    if (_textOperators.contains(operator)) {
      final parts = [
        for (final operand in operands) output(operand, _Place.operand),
      ];
      return part(_row(operator, [for (final p in parts) p.value]), parts);
    }
    return _readsName(node) ? _unreadable(node) : _other(node);
  }

  /// A legacy function, `{'stops': [[zoom, output]]}`, which takes no
  /// expression for an output, so a name cannot be localized inside it: the
  /// name alone where every output is, else left as written.
  _LabelPart function(Map<Object?, Object?> textField) {
    final stops = switch (textField['stops']) {
      final List<Object?> written => written,
      _ => const <Object?>[],
    };
    final outputs = [
      for (final stop in stops)
        switch (stop) {
          [_, final String text, ...] => tokens(text),
          _ => _unreadable(stop),
        },
    ];
    if (outputs.isNotEmpty && outputs.every((part) => part.isName)) {
      return name();
    }
    return _unreadable(textField);
  }
}

/// Whether [expression] nests arrays deeper than [limit], read with a stack of
/// its own and never by recursion.
bool _nestsPast(List<Object?> expression, int limit) {
  final pending = <(int, List<Object?>)>[(1, expression)];
  while (pending.isNotEmpty) {
    final (depth, node) = pending.removeLast();
    if (depth > limit) return true;
    for (final child in node) {
      if (child is List<Object?>) pending.add((depth + 1, child));
    }
  }
  return false;
}

/// Whether two labels state the same thing, member by member, read with a
/// stack of its own at any depth.
bool _sameLabel(Object? a, Object? b) {
  final pending = <(Object?, Object?)>[(a, b)];
  while (pending.isNotEmpty) {
    final (left, right) = pending.removeLast();
    if (left is List<Object?> && right is List<Object?>) {
      if (left.length != right.length) return false;
      for (var index = 0; index < left.length; index++) {
        pending.add((left[index], right[index]));
      }
    } else if (left is Map<Object?, Object?> &&
        right is Map<Object?, Object?>) {
      if (left.length != right.length) return false;
      for (final entry in left.entries) {
        if (!right.containsKey(entry.key)) return false;
        pending.add((entry.value, right[entry.key]));
      }
    } else if (left is List<Object?> ||
        right is List<Object?> ||
        left is Map<Object?, Object?> ||
        right is Map<Object?, Object?>) {
      return false;
    } else if (left != right) {
      return false;
    }
  }
  return true;
}
