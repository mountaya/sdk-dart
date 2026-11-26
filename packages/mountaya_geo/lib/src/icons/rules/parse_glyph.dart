import '../../style/rules/ascii_lowercase.dart';
import '../../style/rules/trim_white_space.dart';
import '../contracts/glyph_shape.dart';
import 'kept_glyph_value.dart';

/// The SVG shapes a glyph may hold, the only elements a parsed glyph answers.
const Set<String> glyphShapeTags = {
  'circle',
  'ellipse',
  'line',
  'path',
  'polygon',
  'polyline',
  'rect',
};

/// Every attribute a glyph's shape keeps: its geometry, its fill rules, a fill
/// and a stroke that name no colour of their own, and how a stroked line ends
/// and turns, and nothing else, so no style, no handler, no reference and no
/// namespaced attribute survives.
///
/// A stroke's width is not among them: the width is the set's, so no glyph
/// draws heavier than the set it belongs to. A renderer that maps them onto its
/// own names covers every one.
const Set<String> glyphAttributes = {
  'clip-rule',
  'cx',
  'cy',
  'd',
  'fill',
  'fill-rule',
  'height',
  'points',
  'r',
  'rx',
  'ry',
  'stroke',
  'stroke-linecap',
  'stroke-linejoin',
  'stroke-miterlimit',
  'transform',
  'width',
  'x',
  'x1',
  'x2',
  'y',
  'y1',
  'y2',
};

/// A group, read for its transform and never answered.
const String _group = 'g';

/// The document element, read through.
const String _document = 'svg';

/// The shapes [markup], a glyph's inner SVG markup as an icon set answers it,
/// reads into, in document order, with nothing of it executed or fetched
/// (`geo.icons.glyph-parse`).
///
/// A shape (one of [glyphShapeTags]) is read at the top level, inside a group
/// and inside an `svg` wrapper. It keeps the attributes of [glyphAttributes],
/// quoted either way, with white space around the `=` or none, and keyed
/// lowercase: a `fill` or a `stroke` only where it is `currentColor` or `none`,
/// a `stroke-linecap` or a `stroke-linejoin` only as a keyword SVG names it
/// with, each in any letter case, and a `stroke-miterlimit` only as a plain
/// number of at least 1, each kept as written past the white space at its
/// ends. Every group around it hands it its `transform`, outermost first and
/// before its own, joined by a space. Everything else is dropped: an attribute
/// off the list, a `stroke-width` among them, a name holding a namespace or
/// opening with a digit, a hyphen or a dot, and an element that is neither a
/// shape nor a group with all it holds, up to the tag that closes it, since SVG
/// draws nothing inside a `defs`, a `clipPath` or a `mask`. A tag whose name
/// carries a namespace prefix reads as the prefix alone, so `<svg:path>` is an
/// `svg` wrapper and no shape. A shape is no container, so what it holds is
/// dropped too. An element the markup never closes holds nothing and is dropped
/// alone, so a group it never closes hands its transform to no shape. A name
/// written twice keeps its first place and the later of its values a glyph may
/// carry.
///
/// A comment and a CDATA section, to their end or to the end of the markup
/// where they never end, read as one space: they hold no shape, and one written
/// inside a name splits it. A tag is `<`, an optional `/`, then its name at
/// once; one the markup never ends, past its quoted values, is no tag, and the
/// scan goes on from the next `<`. A closing tag closes the nearest element of
/// its own name still open, so a `</g>` ends the group it is paired with
/// wherever it is written, inside an element that is dropped included, and a
/// group opened inside a dropped element closes no other.
///
/// It never refuses: markup that holds no shape answers an empty list. It is a
/// scanner of its own, never a platform's XML parser, which refuses markup that
/// is not well formed, expands entities and may fetch, and it reads the markup
/// in one pass, so the time a glyph takes grows with its length and no faster.
List<GlyphShape> parseGlyph(String markup) {
  final scan = _scanTags(_withoutComments(markup));
  final tags = scan.tags;
  final shapes = <GlyphShape>[];
  final groups = <_OpenGroup>[];

  // The place the walk resumes from after the element opened at [index],
  // dropped with what it holds: the tag that closes it, or the tag itself where
  // the markup never closes it. A group closed inside the dropped element ends
  // there.
  int skip(int index) {
    final end = scan.closings[index] ?? index;
    while (groups.isNotEmpty &&
        groups.last.closesAt > index &&
        groups.last.closesAt <= end) {
      groups.removeLast();
    }
    return end;
  }

  var index = 0;
  while (index < tags.length) {
    final tag = tags[index];
    if (tag.name == _group) {
      final closesAt = scan.closings[index];
      if (tag.isClosing && groups.isNotEmpty && groups.last.closesAt == index) {
        groups.removeLast();
      } else if (tag.isOpen && closesAt != null) {
        final transform = _attributesOf(tag.attributes)['transform'] ?? '';
        groups.add(_OpenGroup(closesAt, transform));
      }
    } else if (tag.isClosing || tag.name == _document) {
      // A closing tag that ends no group the walk holds, and the document
      // element: read through.
    } else if (!glyphShapeTags.contains(tag.name)) {
      index = skip(index);
    } else {
      final attributes = _attributesOf(tag.attributes);
      final transform = [
        for (final group in groups) group.transform,
        attributes['transform'] ?? '',
      ].where((transform) => transform.isNotEmpty);
      if (transform.isNotEmpty) attributes['transform'] = transform.join(' ');
      shapes.add(
        GlyphShape(tag: tag.name, attributes: Map.unmodifiable(attributes)),
      );
      index = skip(index);
    }
    index += 1;
  }
  return shapes;
}

/// A group the walk stands inside: the place of the tag that closes it, and
/// its own transform.
final class _OpenGroup {
  _OpenGroup(this.closesAt, this.transform);

  final int closesAt;
  final String transform;
}

/// One tag of the markup: its name lowercase, whether it closes or opens an
/// element, and its attribute list unread.
final class _Tag {
  _Tag(this.name, this.isClosing, this.isOpen, this.attributes);

  final String name;
  final bool isClosing;
  final bool isOpen;
  final String attributes;
}

/// The markup's tags in order, and the place of the tag that closes each
/// element closed, keyed by the place of its opening tag.
final class _TagScan {
  _TagScan(this.tags, this.closings);

  final List<_Tag> tags;
  final Map<int, int> closings;
}

const int _greaterThan = 0x3e;
const int _slash = 0x2f;
const int _equals = 0x3d;
const int _doubleQuote = 0x22;
const int _singleQuote = 0x27;

/// [markup] with each comment and CDATA section, to its end or to the
/// markup's, written as one space, so the names on either side of one never
/// join.
String _withoutComments(String markup) {
  if (!markup.contains('<!')) return markup;
  final out = StringBuffer();
  var at = 0;
  var run = 0;
  while (at < markup.length) {
    var end = -1;
    if (markup.startsWith('<!--', at)) {
      final close = markup.indexOf('-->', at + 4);
      end = close < 0 ? markup.length : close + 3;
    } else if (markup.startsWith('<![CDATA[', at)) {
      final close = markup.indexOf(']]>', at + 9);
      end = close < 0 ? markup.length : close + 3;
    }
    if (end < 0) {
      at += 1;
      continue;
    }
    out
      ..write(markup.substring(run, at))
      ..write(' ');
    at = end;
    run = end;
  }
  out.write(markup.substring(run));
  return out.toString();
}

/// Whether [unit] may open a tag's name: an ASCII letter.
bool _opensName(int unit) =>
    (unit >= 0x61 && unit <= 0x7a) || (unit >= 0x41 && unit <= 0x5a);

/// Whether [unit] may continue a tag's name: an ASCII letter, a digit or a
/// hyphen.
bool _continuesName(int unit) =>
    _opensName(unit) || (unit >= 0x30 && unit <= 0x39) || unit == 0x2d;

/// Whether [unit] may be in an attribute's name: an ASCII letter, a digit,
/// `_`, `.`, `:` or `-`.
bool _inAttributeName(int unit) =>
    _continuesName(unit) || unit == 0x5f || unit == 0x2e || unit == 0x3a;

/// The markup's tags, each closing tag paired with the nearest element of its
/// name still open.
_TagScan _scanTags(String markup) {
  final tags = <_Tag>[];
  final closings = <int, int>{};
  final opened = <String, List<int>>{};
  // A mark at each place an attribute list was read from without finding its
  // end: what follows a place reads the same whichever tag reached it, so a run
  // of tags that never end is one pass.
  final read = List<bool>.filled(markup.length, false);
  var at = markup.indexOf('<');
  while (at >= 0) {
    final closing =
        at + 1 < markup.length && markup.codeUnitAt(at + 1) == _slash;
    final nameAt = at + 1 + (closing ? 1 : 0);
    var nameEnd = nameAt;
    if (nameEnd < markup.length && _opensName(markup.codeUnitAt(nameEnd))) {
      nameEnd += 1;
      while (nameEnd < markup.length &&
          _continuesName(markup.codeUnitAt(nameEnd))) {
        nameEnd += 1;
      }
    }
    final end = nameEnd == nameAt ? -1 : _tagEnd(markup, nameEnd, read);
    if (end < 0) {
      at = markup.indexOf('<', at + 1);
      continue;
    }
    final name = asciiLowercase(markup.substring(nameAt, nameEnd));
    final selfClosing = end > nameEnd && markup.codeUnitAt(end - 1) == _slash;
    final open = !closing && !selfClosing;
    if (open) {
      opened.putIfAbsent(name, () => <int>[]).add(tags.length);
    } else if (closing) {
      final held = opened[name];
      if (held != null && held.isNotEmpty) {
        closings[held.removeLast()] = tags.length;
      }
    }
    tags.add(
      _Tag(
        name,
        closing,
        open,
        markup.substring(nameEnd, selfClosing ? end - 1 : end),
      ),
    );
    at = markup.indexOf('<', end + 1);
  }
  return _TagScan(tags, closings);
}

/// The place of the `>` that ends the tag whose attribute list starts at
/// [from], read quote by quote, or -1 for a tag the markup never ends: a quote
/// never closed ends none.
int _tagEnd(String markup, int from, List<bool> read) {
  var index = from;
  while (index < markup.length && !read[index]) {
    read[index] = true;
    final unit = markup.codeUnitAt(index);
    if (unit == _greaterThan) return index;
    if (unit != _doubleQuote && unit != _singleQuote) {
      index += 1;
      continue;
    }
    final close = markup.indexOf(String.fromCharCode(unit), index + 1);
    if (close < 0) return -1;
    index = close + 1;
  }
  return -1;
}

/// The attributes of one tag's [list] a glyph keeps, keyed lowercase.
///
/// A name is a whole run of the characters names are written in, so
/// `sodipodi:rx` is never the `rx` it ends in; one with no quoted value is
/// skipped whole; a name written twice keeps its first place and the later of
/// its values a glyph may carry.
Map<String, String> _attributesOf(String list) {
  final attributes = <String, String>{};
  var index = 0;
  while (index < list.length) {
    if (!_inAttributeName(list.codeUnitAt(index))) {
      index += 1;
      continue;
    }
    var nameEnd = index;
    while (nameEnd < list.length &&
        _inAttributeName(list.codeUnitAt(nameEnd))) {
      nameEnd += 1;
    }
    final name = list.substring(index, nameEnd);
    index = nameEnd;
    var at = index;
    while (at < list.length && isWhiteSpace(list.codeUnitAt(at))) {
      at += 1;
    }
    if (at >= list.length || list.codeUnitAt(at) != _equals) continue;
    at += 1;
    while (at < list.length && isWhiteSpace(list.codeUnitAt(at))) {
      at += 1;
    }
    if (at >= list.length) continue;
    final quote = list.codeUnitAt(at);
    if (quote != _doubleQuote && quote != _singleQuote) continue;
    final close = list.indexOf(String.fromCharCode(quote), at + 1);
    if (close < 0) continue;
    final value = list.substring(at + 1, close);
    index = close + 1;
    final key = asciiLowercase(name);
    if (!glyphAttributes.contains(key)) continue;
    if (keptGlyphValue(key, value) case final kept?) attributes[key] = kept;
  }
  return attributes;
}
