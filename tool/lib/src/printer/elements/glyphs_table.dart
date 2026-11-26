import 'dart_layout.dart';
import 'elements_table_exception.dart';
import 'table_reading.dart';
import 'tokens_table.dart';

/// One glyph set of the glyph table, read and checked.
final class TableGlyphSet {
  /// Creates the set [key].
  const TableGlyphSet({
    required this.key,
    required this.paint,
    required this.strokeWidth,
    required this.viewBox,
    required this.glyphs,
  });

  /// The set's key in the table, `marker` or `control`, which is its name.
  final String key;

  /// The set's paint, `fill` or `stroke`.
  final String paint;

  /// The width the set strokes at.
  final num strokeWidth;

  /// The side of the set's square box.
  final num viewBox;

  /// Each glyph's name and markup, in the table's order.
  final List<(String, String)> glyphs;
}

/// One of Mountaya's own drawings, read and checked: its name and the Dart
/// that builds it.
final class TableDrawing {
  /// Creates the drawing [name] built by [node].
  const TableDrawing(
    this.name,
    this.node, {
    this.castsShadow = false,
    this.paintsGradient = false,
  });

  /// The drawing's name.
  final String name;

  /// The Dart that builds the drawing.
  final DartNode node;

  /// Whether the drawing casts a shadow of its own.
  final bool castsShadow;

  /// Whether a shape of the drawing is filled with a gradient.
  final bool paintsGradient;
}

/// The glyph table, `glyphs.json`, read and checked against the tokens table.
final class GlyphsTable {
  GlyphsTable._(
    this.package,
    this.version,
    this.sets,
    this.drawings,
    this.paintsHex,
  );

  /// Reads [json], refusing a member the printer has no place for, a set that
  /// could not be drawn (`geo.icons.glyph-set`), a glyph with no name, Lucide
  /// name or markup or one named twice, and a drawing with no name, no box of
  /// four numbers, no shapes, a paint naming no colour of [tokens], an opacity
  /// that is no number from 0 to 1, a shadow that is no blur, offset and colour,
  /// or a gradient that is no two ends and two stops or more in order.
  factory GlyphsTable.read(Object? json, TokensTable tokens) {
    final members = tableMembers(
      json,
      'glyphs.json',
      allowed: {'source', 'artwork', ...setKeys},
    );
    final source = tableMembers(
      members['source'],
      'glyphs.json `source`',
      allowed: {'package', 'version'},
    );
    final package = source['package'];
    final version = source['version'];
    if (package is! String || version is! String) {
      throw const ElementsTableException(
        'sdk/elements/glyphs.json `source` names no package and version',
      );
    }
    final sets = [
      for (final key in setKeys)
        _set(
          members[key] ??
              (throw ElementsTableException(
                'sdk/elements/glyphs.json carries no `$key` set',
              )),
          key,
        ),
    ];
    final artwork = members['artwork'] ?? const <Object?>[];
    if (artwork is! List<Object?>) {
      throw const ElementsTableException(
        'sdk/elements/glyphs.json `artwork` is no list',
      );
    }
    final reader = _DrawingReader(tokens.colorMembers);
    final names = <String>{};
    final drawings = <TableDrawing>[];
    for (final drawing in artwork) {
      final read = reader.drawing(drawing);
      if (!names.add(read.name)) {
        throw ElementsTableException(
          'sdk/elements/glyphs.json names the drawing `${read.name}` twice',
        );
      }
      drawings.add(read);
    }
    return GlyphsTable._(package, version, sets, drawings, reader.paintsHex);
  }

  /// The sets the table holds, in the order they are printed: the static each
  /// is on `GlyphSet`.
  static const List<String> setKeys = ['marker', 'control'];

  /// The package the markup is read from, `lucide-static`.
  final String package;

  /// The package's version.
  final String version;

  /// The sets, in [setKeys]' order.
  final List<TableGlyphSet> sets;

  /// The drawings, in the table's order.
  final List<TableDrawing> drawings;

  /// Whether a drawing paints in a colour of its own, so the printed file
  /// names `HexColor`.
  final bool paintsHex;

  /// Whether a drawing casts a shadow, so the printed file names
  /// `DrawingShadow`.
  bool get castsShadow => drawings.any((drawing) => drawing.castsShadow);

  /// Whether a drawing fills a shape with a gradient, so the printed file
  /// names `DrawingGradient` and `DrawingGradientStop`.
  bool get paintsGradient => drawings.any((drawing) => drawing.paintsGradient);
}

TableGlyphSet _set(Object? json, String key) {
  final place = 'glyphs.json `$key`';
  final members = tableMembers(
    json,
    place,
    allowed: {'paint', 'strokeWidth', 'viewBox', 'glyphs'},
  );
  final paint = members['paint'];
  if (paint != 'fill' && paint != 'stroke') {
    throw ElementsTableException(
      'sdk/elements/$place paints neither `fill` nor `stroke`',
    );
  }
  // A set is printed only where it can be drawn (`geo.icons.glyph-set`): a
  // stroke set strokes at a width above 0, and a fill set reads one from 0.
  final width = members['strokeWidth'];
  final strokes = paint == 'stroke';
  if (width is! num || !width.isFinite || (strokes ? width <= 0 : width < 0)) {
    throw ElementsTableException(
      'sdk/elements/$place states no `strokeWidth` ${strokes ? 'above' : 'from'} '
      '0',
    );
  }
  final box = members['viewBox'];
  if (box is! num || !box.isFinite || box <= 0) {
    throw ElementsTableException(
      'sdk/elements/$place states no `viewBox` above 0',
    );
  }
  final entries = members['glyphs'];
  if (entries is! List<Object?>) {
    throw ElementsTableException('sdk/elements/$place holds no `glyphs` list');
  }
  final names = <String>{};
  final glyphs = <(String, String)>[];
  for (final entry in entries) {
    final glyph = tableMembers(
      entry,
      '$place glyph',
      allowed: {'name', 'lucide', 'markup'},
    );
    final name = glyph['name'];
    final markup = glyph['markup'];
    if (name is! String ||
        name.isEmpty ||
        glyph['lucide'] is! String ||
        markup is! String) {
      throw ElementsTableException(
        'sdk/elements/$place holds a glyph with no name, Lucide name or markup',
      );
    }
    if (!names.add(name)) {
      throw ElementsTableException(
        'sdk/elements/$place names the glyph `$name` twice',
      );
    }
    glyphs.add((name, markup));
  }
  return TableGlyphSet(
    key: key,
    paint: paint as String,
    strokeWidth: width,
    viewBox: box,
    glyphs: glyphs,
  );
}

final class _DrawingReader {
  _DrawingReader(this.colors);

  /// The member each colour token is printed as, by the table's name.
  final Map<String, String> colors;

  bool paintsHex = false;

  bool _paintsGradient = false;

  TableDrawing drawing(Object? json) {
    final members = tableMembers(
      json,
      'glyphs.json drawing',
      allowed: {'name', 'viewBox', 'shapes', 'opacity', 'shadow'},
    );
    final name = members['name'];
    if (name is! String || name.isEmpty) {
      throw const ElementsTableException(
        'sdk/elements/glyphs.json holds a drawing with no name',
      );
    }
    final place = 'glyphs.json `artwork.$name`';
    final box = members['viewBox'];
    if (box is! List<Object?> ||
        box.length != 4 ||
        !box.every((side) => side is num && side.isFinite) ||
        !((box[2] as num) > 0 && (box[3] as num) > 0)) {
      throw ElementsTableException(
        'sdk/elements/$place states no `viewBox` of four numbers',
      );
    }
    final shapes = members['shapes'];
    if (shapes is! List<Object?> || shapes.isEmpty) {
      throw ElementsTableException('sdk/elements/$place holds no shapes');
    }
    _paintsGradient = false;
    final opacity = opacityOf(members, place);
    final shadow = members['shadow'];
    final shaped = [
      for (var index = 0; index < shapes.length; index++)
        DartEntry(_shape(shapes[index], '$place shape $index')),
    ];
    return TableDrawing(
      name,
      castsShadow: shadow != null,
      paintsGradient: _paintsGradient,
      DartNode.group('GlyphDrawing(', [
        DartEntry(
          DartNode.group('[', [
            for (final side in box)
              DartEntry(DartNode.atom(dartNumber(side as num))),
          ], ']'),
          lead: 'viewBox: ',
        ),
        DartEntry(DartNode.group('[', shaped, ']'), lead: 'shapes: '),
        if (opacity != null)
          DartEntry(DartNode.atom(dartNumber(opacity)), lead: 'opacity: '),
        if (shadow != null)
          DartEntry(_shadow(shadow, '$place shadow'), lead: 'shadow: '),
      ], ')'),
    );
  }

  /// The Dart that builds a drawing's shadow: its silhouette offset by `dx`
  /// and `dy`, blurred by a Gaussian of the standard deviation `blur`, in a
  /// colour of its own.
  DartNode _shadow(Object? json, String place) {
    final members = tableMembers(
      json,
      place,
      allowed: {'blur', 'dx', 'dy', 'hex', 'opacity'},
    );
    final entries = <DartEntry>[];
    for (final key in ['dx', 'dy', 'blur']) {
      final value = members[key];
      if (value is! num || !value.isFinite || (key == 'blur' && value < 0)) {
        throw ElementsTableException(
          'sdk/elements/$place states no `$key` that is a finite number'
          '${key == 'blur' ? ' from 0' : ''}',
        );
      }
      entries.add(DartEntry(DartNode.atom(dartNumber(value)), lead: '$key: '));
    }
    paintsHex = true;
    final color = hexColorNode({
      'hex': members['hex'],
      if (members.containsKey('opacity')) 'opacity': members['opacity'],
    }, place);
    entries.add(DartEntry(color, lead: 'color: '));
    return DartNode.group('DrawingShadow(', entries, ')');
  }

  /// The Dart that builds a shape's linear gradient: its two ends `from` and
  /// `to` in the drawing's units, and its stops, each an `offset` from 0 to 1
  /// no lower than the one before it and a colour.
  DartNode _linear(Object? json, String place) {
    final members = tableMembers(json, place, allowed: {'from', 'to', 'stops'});
    DartNode end(String key) {
      final point = members[key];
      if (point is! List<Object?> ||
          point.length != 2 ||
          !point.every((value) => value is num && value.isFinite)) {
        throw ElementsTableException(
          'sdk/elements/$place states no `$key` of two numbers',
        );
      }
      return DartNode.group('[', [
        for (final value in point)
          DartEntry(DartNode.atom(dartNumber(value as num))),
      ], ']');
    }

    final stops = members['stops'];
    if (stops is! List<Object?> || stops.length < 2) {
      throw ElementsTableException(
        'sdk/elements/$place holds no two stops or more',
      );
    }
    var last = 0.0;
    final printed = <DartEntry>[];
    for (var index = 0; index < stops.length; index++) {
      final stop = tableMembers(
        stops[index],
        '$place stop $index',
        allowed: {'offset', 'hex', 'opacity'},
      );
      final offset = stop['offset'];
      if (offset is! num || !(offset >= last && offset <= 1)) {
        throw ElementsTableException(
          'sdk/elements/$place stop $index states no `offset` from the one '
          'before it to 1',
        );
      }
      last = offset.toDouble();
      paintsHex = true;
      printed.add(
        DartEntry(
          DartNode.group('DrawingGradientStop(', [
            DartEntry(DartNode.atom(dartNumber(offset)), lead: 'offset: '),
            DartEntry(
              hexColorNode({
                'hex': stop['hex'],
                if (stop.containsKey('opacity')) 'opacity': stop['opacity'],
              }, '$place stop $index'),
              lead: 'color: ',
            ),
          ], ')'),
        ),
      );
    }
    _paintsGradient = true;
    return DartNode.group('DrawingPaint.linear(', [
      DartEntry(
        DartNode.group('DrawingGradient(', [
          DartEntry(end('from'), lead: 'from: '),
          DartEntry(end('to'), lead: 'to: '),
          DartEntry(DartNode.group('[', printed, ']'), lead: 'stops: '),
        ], ')'),
      ),
    ], ')');
  }

  DartNode _shape(Object? json, String place) {
    final shape = tableMembers(
      json,
      place,
      allowed: {'markup', 'fill', 'stroke'},
    );
    final markup = shape['markup'];
    if (markup is! String) {
      throw ElementsTableException('sdk/elements/$place holds no markup');
    }
    final entries = [
      DartEntry(DartNode.atom(dartString(markup)), lead: 'markup: '),
    ];
    if (shape['fill'] case final fill?) {
      final members = tableMembers(
        fill,
        '$place fill',
        allowed: {'hex', 'token', 'opacity', 'linear'},
      );
      if (members['linear'] case final linear?) {
        if (members.length != 1) {
          throw ElementsTableException(
            'sdk/elements/$place fill states a `linear` gradient beside a '
            'colour',
          );
        }
        entries.add(
          DartEntry(_linear(linear, '$place fill linear'), lead: 'fill: '),
        );
      } else {
        entries.add(DartEntry(_paint(members, '$place fill'), lead: 'fill: '));
      }
    }
    if (shape['stroke'] case final stroke?) {
      final members = tableMembers(
        stroke,
        '$place stroke',
        allowed: {'hex', 'token', 'opacity', 'width'},
      );
      final width = members['width'];
      if (width is! num || !width.isFinite || width <= 0) {
        throw ElementsTableException(
          'sdk/elements/$place stroke states no `width` above 0',
        );
      }
      entries
        ..add(DartEntry(_paint(members, '$place stroke'), lead: 'stroke: '))
        ..add(
          DartEntry(DartNode.atom(dartNumber(width)), lead: 'strokeWidth: '),
        );
    }
    return DartNode.group('PaintedShape(', entries, ')');
  }

  /// The Dart that builds a drawing's paint, a colour of its own or one of the
  /// tokens' colours.
  DartNode _paint(Map<String, Object?> members, String place) {
    final hex = members.containsKey('hex');
    final token = members['token'];
    if (hex && token == null) {
      paintsHex = true;
      final color = hexColorNode({
        'hex': members['hex'],
        if (members.containsKey('opacity')) 'opacity': members['opacity'],
      }, place);
      return DartNode.atom('DrawingPaint.color(${color.text})');
    }
    if (!hex && token != null) {
      if (token is! String || !colors.containsKey(token)) {
        throw ElementsTableException(
          'sdk/elements/$place names no colour of the tokens table',
        );
      }
      final opacity = opacityOf(members, place) ?? 1;
      return DartNode.atom(
        opacity == 1
            ? 'DrawingPaint.token(token: ${dartString(token)})'
            : 'DrawingPaint.token(token: ${dartString(token)}, '
                  'opacity: ${dartNumber(opacity)})',
      );
    }
    throw ElementsTableException(
      'sdk/elements/$place states neither a `hex` nor a `token`, or both',
    );
  }
}
