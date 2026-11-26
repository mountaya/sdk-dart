/// [template] with [value] in place of its placeholder
/// (`geo.i18n.counted-words`): the first `{name}` it holds, a name of ASCII
/// letters and digits led by a letter.
///
/// The value is the one an element hands the word, which the locale services
/// already wrote, and it is written exactly as handed: `$&` and `\1` are text,
/// never a pattern, so a figure that holds them stays that figure. A template
/// that holds no placeholder is written as it is. The elements' words table
/// writes a template with one placeholder, `'{elapsed} stop'`.
String filledText(String template, String value) {
  final placeholder = firstPlaceholder(template);
  if (placeholder == null) return template;
  return template.replaceRange(placeholder.$1, placeholder.$2, value);
}

/// [template] with each of [values] in every placeholder named by its key
/// (`geo.i18n.counted-words`), wherever the words put it: `{min}` and `{max}`
/// of the readout's band range, `{start}` and `{end}` of a zone's window.
///
/// A placeholder is `{`, a name of ASCII letters and digits led by a letter,
/// and `}`, and its name is compared exactly. A placeholder no value names is
/// written as it stands, `{upper}` among them, and each value is written
/// exactly as handed, as [filledText] writes its one: `$&` and `\1` are text.
/// A language's words may put the placeholders in any order, `Up to {max},
/// from {min}`, and each takes its own value.
String filledTextByName(String template, Map<String, String> values) {
  final written = StringBuffer();
  var start = 0;
  var index = 0;
  while (index < template.length) {
    final placeholder = _placeholderAt(template, index);
    if (placeholder == null) {
      index += 1;
      continue;
    }
    final value = values[template.substring(index + 1, placeholder - 1)];
    if (value != null) {
      written
        ..write(template.substring(start, index))
        ..write(value);
      start = placeholder;
    }
    index = placeholder;
  }
  written.write(template.substring(start));
  return written.toString();
}

/// The index past the placeholder that opens at [opening] in [text], or `null`
/// where no placeholder opens there.
int? _placeholderAt(String text, int opening) {
  if (text.codeUnitAt(opening) != 0x7b) return null;
  var cursor = opening + 1;
  while (cursor < text.length &&
      _isNameCharacter(
        text.codeUnitAt(cursor),
        leading: cursor == opening + 1,
      )) {
    cursor += 1;
  }
  if (cursor == opening + 1 ||
      cursor >= text.length ||
      text.codeUnitAt(cursor) != 0x7d) {
    return null;
  }
  return cursor + 1;
}

/// Where the first placeholder [text] holds stands, as the UTF-16 index of its
/// `{` and the index past its `}`: `{`, a name of ASCII letters and digits led
/// by a letter, and `}`, the one named [name] where a name is given, compared
/// exactly, or `null` where it holds none.
///
/// Every character it reads past is ASCII, which no surrogate and no combining
/// mark is, so it stands where a reading code point by code point finds it.
(int, int)? firstPlaceholder(String text, {String? name}) {
  var index = 0;
  while (index < text.length) {
    final opening = index;
    index += 1;
    final past = _placeholderAt(text, opening);
    if (past == null) continue;
    if (name != null && text.substring(opening + 1, past - 1) != name) {
      continue;
    }
    return (opening, past);
  }
  return null;
}

/// Whether [unit] may stand in a placeholder's name: an ASCII letter, or an
/// ASCII digit past its first character.
bool _isNameCharacter(int unit, {required bool leading}) {
  if ((unit >= 0x61 && unit <= 0x7a) || (unit >= 0x41 && unit <= 0x5a)) {
    return true;
  }
  return !leading && unit >= 0x30 && unit <= 0x39;
}
