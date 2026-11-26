/// The page width the printed files are laid out at, `dart format`'s own.
const int pageWidth = 80;

/// A piece of Dart the printer lays out as `dart format` would: an [atom] the
/// formatter never breaks, or a [group] of entries between two brackets, which
/// stays on one line where it fits and otherwise holds one entry per line.
final class DartNode {
  /// Text no formatter breaks: a literal, a name, a short call.
  const DartNode.atom(this.text) : open = '', entries = const [], close = '';

  /// Entries between [open] and [close], `{`, `[` or `Name(`, separated by
  /// commas.
  const DartNode.group(this.open, this.entries, this.close) : text = '';

  /// The text of an atom.
  final String text;

  /// The bracket a group opens with, the name of a call included.
  final String open;

  /// The entries of a group, in order.
  final List<DartEntry> entries;

  /// The bracket a group closes with.
  final String close;

  /// Whether the node is bracketed, its entries between [open] and [close].
  bool get isGroup => open.isNotEmpty;

  /// The node on one line.
  String get flat => isGroup
      ? '$open${[for (final entry in entries) entry.flat].join(', ')}$close'
      : text;
}

/// One entry of a group: a value, led by a map key or an argument's name,
/// `'en': ` or `light: `, where it has one.
final class DartEntry {
  /// Creates the entry of [value] led by [lead].
  const DartEntry(this.value, {this.lead = ''});

  /// What leads the value, `'key': ` or `name: `, or nothing.
  final String lead;

  /// The node the entry holds, after its lead.
  final DartNode value;

  /// The entry on one line.
  String get flat => '$lead${value.flat}';
}

/// The lines [value] is laid out on at [indent], led by [lead] and followed by
/// [tail], as `dart format`'s tall style lays out a collection or a call.
///
/// What fits on one line stays there. A group that does not is split, one
/// entry a line two spaces in, each followed by a comma, the closing bracket on
/// a line of its own. An atom that does not fit moves to the next line four
/// spaces in, after its lead, whether it fits there or not, as the formatter
/// does at the language version of the package it prints into, 3.10.
List<String> layOut(
  DartNode value, {
  int indent = 0,
  String lead = '',
  String tail = '',
}) {
  final pad = ' ' * indent;
  final line = '$pad$lead${value.flat}$tail';
  if (line.length <= pageWidth) return [line];
  if (value.isGroup && value.entries.isNotEmpty) {
    return [
      '$pad$lead${value.open}',
      for (final entry in value.entries)
        ...layOut(entry.value, indent: indent + 2, lead: entry.lead, tail: ','),
      '$pad${value.close}$tail',
    ];
  }
  if (lead.isEmpty) return [line];
  return ['$pad${lead.trimRight()}', '$pad    ${value.flat}$tail'];
}

/// [text] as a Dart string literal: single-quoted unless it holds a single
/// quote and no double one, with every character a literal cannot hold as
/// written escaped, `$` and the backslash included.
String dartString(String text) {
  final quote = text.contains("'") && !text.contains('"') ? '"' : "'";
  final out = StringBuffer(quote);
  for (final rune in text.runes) {
    switch (rune) {
      case 0x5c:
        out.write(r'\\');
      case 0x24:
        out.write(r'\$');
      case 0x0a:
        out.write(r'\n');
      case 0x0d:
        out.write(r'\r');
      case 0x09:
        out.write(r'\t');
      case _ when rune == quote.codeUnitAt(0):
        out.write('\\$quote');
      case _ when rune < 0x20 || rune == 0x7f:
        out.write('\\x${rune.toRadixString(16).padLeft(2, '0')}');
      case _ when rune >= 0xd800 && rune <= 0xdfff:
        out.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
      case 0x2028 || 0x2029:
        out.write('\\u${rune.toRadixString(16)}');
      default:
        out.writeCharCode(rune);
    }
  }
  out.write(quote);
  return out.toString();
}

/// [value] as the shortest Dart literal that reads back as it in a `double`
/// context: a whole number with no fraction.
String dartNumber(num value) {
  if (value is int) return '$value';
  if (value == value.truncateToDouble() && value.abs() < 9007199254740992) {
    return '${value.toInt()}';
  }
  return '$value';
}

/// [text] as `///` documentation at [indent], wrapped to the page width, each
/// paragraph, parted by a blank line in [text], parted by an empty `///` line.
List<String> docLines(String text, {int indent = 0}) =>
    commentLines(text, indent: indent, marker: '///');

/// [text] as comment lines led by [marker] at [indent], wrapped to the page
/// width at word boundaries, each paragraph parted by an empty comment line.
List<String> commentLines(String text, {int indent = 0, String marker = '//'}) {
  final pad = ' ' * indent;
  final width = pageWidth - indent - marker.length - 1;
  final lines = <String>[];
  final paragraphs = text.split('\n\n');
  for (var index = 0; index < paragraphs.length; index++) {
    if (index > 0) lines.add('$pad$marker');
    var line = '';
    for (final word in paragraphs[index].split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      if (line.isEmpty) {
        line = word;
      } else if (line.length + 1 + word.length <= width) {
        line = '$line $word';
      } else {
        lines.add('$pad$marker $line');
        line = word;
      }
    }
    if (line.isNotEmpty) lines.add('$pad$marker $line');
  }
  return lines;
}
