/// How a contract name or value is spelled as Dart source.
abstract final class DartText {
  /// The column no printed line passes where it can help it: `dart format`'s page width, which
  /// is the repository's (SPEC.md section 10).
  static const int width = 80;

  /// The words Dart reserves, which no identifier may be.
  static const Set<String> reservedWords = {
    'assert',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'default',
    'do',
    'else',
    'enum',
    'extends',
    'false',
    'final',
    'finally',
    'for',
    'if',
    'in',
    'is',
    'new',
    'null',
    'rethrow',
    'return',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'var',
    'void',
    'while',
    'with',
  };

  /// The built-in identifiers, which no type may be named.
  static const Set<String> builtInIdentifiers = {
    'abstract',
    'as',
    'covariant',
    'deferred',
    'dynamic',
    'export',
    'extension',
    'external',
    'factory',
    'Function',
    'get',
    'implements',
    'import',
    'interface',
    'late',
    'library',
    'mixin',
    'operator',
    'part',
    'required',
    'set',
    'static',
    'typedef',
  };

  static final RegExp _identifier = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');

  /// Whether [name] is spelled as Dart reads an identifier a library publishes: ASCII letters,
  /// digits and underscores, a letter first, and no reserved word.
  static bool isMemberName(String name) =>
      _identifier.hasMatch(name) && !reservedWords.contains(name);

  /// Whether [name] can name a type: an identifier that is neither a reserved word nor a
  /// built-in identifier.
  static bool isTypeName(String name) =>
      isMemberName(name) && !builtInIdentifiers.contains(name);

  /// [name] with its first letter upper-cased: `postItineraryPreview` gives
  /// `PostItineraryPreview`.
  static String upperFirst(String name) =>
      name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

  /// [name] with its first letter lower-cased: `StudioItineraries` gives `studioItineraries`.
  static String lowerFirst(String name) =>
      name.isEmpty ? name : name[0].toLowerCase() + name.substring(1);

  /// [name] folded to UpperCamelCase at its dots, underscores and hyphens:
  /// `organization.ai_provider_config.updated` gives `OrganizationAiProviderConfigUpdated`.
  static String upperCamel(String name) => name
      .split(RegExp('[._-]'))
      .where((word) => word.isNotEmpty)
      .map(upperFirst)
      .join();

  /// [name] in `snake_case`, as a printed file is named after its type:
  /// `GeoJSONLineString` gives `geo_json_line_string`.
  static String snakeCase(String name) {
    final out = StringBuffer();
    for (var i = 0; i < name.length; i++) {
      final char = name[i];
      final isUpper = char.toUpperCase() == char && char.toLowerCase() != char;
      if (isUpper && i > 0) {
        final previous = name[i - 1];
        final previousLower =
            previous.toLowerCase() == previous && previous != '_';
        final previousDigit = RegExp('[0-9]').hasMatch(previous);
        final nextLower =
            i + 1 < name.length &&
            name[i + 1].toLowerCase() == name[i + 1] &&
            name[i + 1].toUpperCase() != name[i + 1];
        final previousUpper =
            previous.toUpperCase() == previous &&
            previous.toLowerCase() != previous;
        if (previousLower || previousDigit || (previousUpper && nextLower)) {
          out.write('_');
        }
      }
      out.write(char.toLowerCase());
    }
    return out.toString();
  }

  /// [text] as a Dart string literal in single quotes.
  static String literal(String text) {
    final out = StringBuffer("'");
    for (final rune in text.runes) {
      switch (rune) {
        case 0x5C:
          out.write(r'\\');
        case 0x27:
          out.write(r"\'");
        case 0x24:
          out.write(r'\$');
        case 0x0A:
          out.write(r'\n');
        case 0x0D:
          out.write(r'\r');
        case 0x09:
          out.write(r'\t');
        default:
          if (rune < 0x20) {
            out.write('\\u{${rune.toRadixString(16)}}');
          } else {
            out.writeCharCode(rune);
          }
      }
    }
    out.write("'");
    return out.toString();
  }

  /// [text] as `///` lines at [indent], each paragraph and list item reflowed to [width] by
  /// breaking at spaces, a blank line kept as a bare `///`, a fenced block, a table row and an
  /// indented line kept as written, and a word longer than the line left whole.
  static List<String> docLines(String text, int indent) {
    final prefix = '${' ' * indent}///';
    final room = width - prefix.length - 1;
    final lines = <String>[];
    var words = <String>[];
    var lead = '';
    var hanging = '';
    var inItem = false;
    var fenced = false;
    void flush() {
      if (words.isEmpty) return;
      var current = lead;
      var first = true;
      for (final word in words) {
        final start = first ? lead : hanging;
        if (current.length > start.length &&
            current.length + 1 + word.length > room) {
          lines.add('$prefix $current');
          current = hanging;
          first = false;
        }
        current +=
            (current.length > (first ? lead : hanging).length ? ' ' : '') +
            word;
      }
      lines.add('$prefix $current');
      words = [];
      lead = '';
      hanging = '';
    }

    for (final raw in text.split('\n')) {
      final line = raw.trimRight();
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('```')) {
        flush();
        inItem = false;
        fenced = !fenced;
        lines.add('$prefix $line');
        continue;
      }
      if (fenced) {
        lines.add(line.isEmpty ? prefix : '$prefix $line');
        continue;
      }
      if (line.isEmpty) {
        flush();
        inItem = false;
        lines.add(prefix);
        continue;
      }
      final marker = _marker.firstMatch(line);
      if (marker != null) {
        flush();
        inItem = true;
        lead = marker.group(0) ?? '';
        hanging = ' ' * lead.length;
        words = _words(line.substring(lead.length));
        continue;
      }
      final indented = line.length - trimmed.length;
      if (trimmed.startsWith('|') ||
          trimmed.startsWith('#') ||
          (indented >= 4 && !inItem)) {
        flush();
        inItem = false;
        lines.add('$prefix $line');
        continue;
      }
      if (words.isEmpty && !inItem) {
        lead = ' ' * indented;
        hanging = lead;
      }
      words.addAll(_words(trimmed));
    }
    flush();
    while (lines.isNotEmpty && lines.last == prefix) {
      lines.removeLast();
    }
    while (lines.isNotEmpty && lines.first == prefix) {
      lines.removeAt(0);
    }
    final kept = <String>[];
    for (final line in lines) {
      if (line == prefix && kept.isNotEmpty && kept.last == prefix) continue;
      kept.add(line);
    }
    return kept;
  }

  static final RegExp _marker = RegExp(r'^ *(?:[-*+]|[0-9]+[.)]) +');

  static List<String> _words(String text) => [
    for (final word in text.split(' '))
      if (word.isNotEmpty) word,
  ];

  /// [text] on one line: every run of spaces and line breaks one space, and none at either end.
  static String oneLine(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).join(' ');

  /// A description's first sentence, on one line, which is what a deprecation carries.
  static String firstSentence(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Deprecated by the contract.';
    }
    final paragraph = text.split('\n\n').first;
    final flat = oneLine(paragraph);
    final end = flat.indexOf('. ');
    return end < 0 ? flat : flat.substring(0, end + 1);
  }

  /// The indefinite article [word] takes in prose, `a` or `an`, by the sound it opens with read
  /// aloud rather than by its first letter: `an Invoice`, `an int` and `an itinerary.created`, but
  /// `a Usage`, `a UnitLength` and `a String`.
  ///
  /// A run of capitals, and a word Effective Dart spells as one though it is read as letters
  /// (`Html`, `Sdk`, `Url`), is read letter by letter, so `an SDK` and `an HtmlPage` but `a URL`.
  static String article(String word) {
    final letters = word.replaceFirst(RegExp('^[^A-Za-z]+'), '');
    if (letters.isEmpty) return 'a';
    final capitals = RegExp(r'^[A-Z]{2,}(?=[A-Z][a-z]|[^A-Za-z]|$)')
        .hasMatch(letters);
    final first = RegExp('^[A-Za-z][a-z0-9]*').stringMatch(letters) ?? letters;
    final lower = first.toLowerCase();
    if (capitals || _readAsLetters.contains(lower)) {
      return 'aefhilmnorsx'.contains(lower[0]) ? 'an' : 'a';
    }
    if (_silentH.any(lower.startsWith)) return 'an';
    if (RegExp(r'^(?:eu|ewe|one|once|uni(?!n)|u[bcfgkrstvz][aeiou])')
        .hasMatch(lower)) {
      return 'a';
    }
    return 'aeiou'.contains(lower[0]) ? 'an' : 'a';
  }

  /// The words a name spells as one, as Effective Dart spells an acronym longer than two letters,
  /// that prose reads letter by letter.
  static const Set<String> _readAsLetters = {
    'csv',
    'gpx',
    'html',
    'http',
    'https',
    'kml',
    'llm',
    'mcp',
    'rgb',
    'sdk',
    'sms',
    'sso',
    'svg',
    'uri',
    'url',
    'xml',
  };

  /// The openings whose `h` is not sounded, so the word takes `an`.
  static const List<String> _silentH = [
    'heir',
    'honest',
    'honor',
    'honour',
    'hour',
  ];

  /// Wire values written as prose: `a`, `a` and `b`, or `a`, `b` and `c`.
  static String listed(List<String> values) {
    final quoted = [for (final value in values) '`$value`'];
    if (quoted.length < 2) return quoted.join();
    return '${quoted.sublist(0, quoted.length - 1).join(', ')} and ${quoted.last}';
  }
}
