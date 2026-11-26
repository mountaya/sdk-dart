import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart';

/// The outline of [shape], one shape of a glyph, as SVG draws it, in the units of its set's box
/// and before its transform, or `null` where the shape draws nothing.
///
/// A `path` is its path data; a `circle`, an `ellipse` and a `rect` are the shapes SVG 2 lays
/// them out as, a radius left out of an ellipse or a rectangle's corner taking the other's and a
/// corner held within half the rectangle's side; a `line` is its two ends; a `polyline` and a
/// `polygon` their points, a polygon closed. A shape of no size draws nothing. A length is a
/// number, its unit `px` where it states one, and a length no number reads as one left out. The
/// geometry is SVG's own grammar, read here since `dart:ui` reads none of it: Geo parses a glyph
/// into shapes and stops at their attributes.
Path? shapePath(GlyphShape shape) {
  double? length(String name) => switch (shape.attributes[name]) {
    final String written => _svgLength(written),
    null => null,
  };
  switch (shape.tag) {
    case 'path':
      return switch (shape.attributes['d']) {
        final String data => _svgPathData(data),
        null => null,
      };
    case 'circle':
      final r = length('r');
      if (r == null || r <= 0) return null;
      final center = Offset(length('cx') ?? 0, length('cy') ?? 0);
      return Path()..addOval(Rect.fromCircle(center: center, radius: r));
    case 'ellipse':
      final rx = length('rx') ?? length('ry');
      final ry = length('ry') ?? length('rx');
      if (rx == null || ry == null || rx <= 0 || ry <= 0) return null;
      final center = Offset(length('cx') ?? 0, length('cy') ?? 0);
      return Path()..addOval(
        Rect.fromCenter(center: center, width: 2 * rx, height: 2 * ry),
      );
    case 'rect':
      final width = length('width');
      final height = length('height');
      if (width == null || height == null || width <= 0 || height <= 0) {
        return null;
      }
      final rect = Rect.fromLTWH(
        length('x') ?? 0,
        length('y') ?? 0,
        width,
        height,
      );
      // A corner a radius states below 0 is no corner; one left out takes the other's.
      final rx = switch (length('rx')) {
        final double value when value >= 0 => value,
        _ => null,
      };
      final ry = switch (length('ry')) {
        final double value when value >= 0 => value,
        _ => null,
      };
      final cornerX = math.min(rx ?? ry ?? 0, width / 2);
      final cornerY = math.min(ry ?? rx ?? 0, height / 2);
      if (cornerX <= 0 || cornerY <= 0) return Path()..addRect(rect);
      return Path()..addRRect(RRect.fromRectXY(rect, cornerX, cornerY));
    case 'line':
      return Path()
        ..moveTo(length('x1') ?? 0, length('y1') ?? 0)
        ..lineTo(length('x2') ?? 0, length('y2') ?? 0);
    case 'polyline' || 'polygon':
      final points = _svgPoints(shape.attributes['points'] ?? '');
      if (points.isEmpty) return null;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      if (shape.tag == 'polygon') path.close();
      return path;
    default:
      return null;
  }
}

/// The transform an SVG transform list [list] states, as the column-major 4 by 4 matrix
/// `Canvas.transform` takes, or `null` for no transform.
///
/// Each of its transforms applies to a point in turn from the last to the first, as SVG nests
/// them: a group's transform, which Geo's parse folds before a shape's own, places the shape
/// after the shape's own has. It reads `matrix`, `translate`, `scale`, `rotate`, about the origin
/// or a centre it states, `skewX` and `skewY`, each angle in degrees, separated by white space or
/// a comma, and answers no transform at all for a list that holds anything else, as a renderer
/// reads a list in error: no part of it applies. An empty list is no transform.
Float64List? svgTransform(String list) {
  final scanner = _SvgScanner(list)..skipWhiteSpace();
  if (scanner.isAtEnd) return null;
  var transform = _Affine.identity;
  while (!scanner.isAtEnd) {
    final next = _nextTransform(scanner);
    if (next == null) return null;
    // The later transform applies to a point first.
    transform = transform.times(next);
    scanner.skipSeparator();
  }
  return transform.matrix4;
}

/// A 2D affine transform `[a c tx; b d ty]`, mapping (x, y) to (a x + c y + tx, b x + d y + ty).
final class _Affine {
  const _Affine(this.a, this.b, this.c, this.d, this.tx, this.ty);

  static const identity = _Affine(1, 0, 0, 1, 0, 0);

  final double a;
  final double b;
  final double c;
  final double d;
  final double tx;
  final double ty;

  /// This transform after [other]: a point goes through [other] first.
  _Affine times(_Affine other) => _Affine(
    a * other.a + c * other.b,
    b * other.a + d * other.b,
    a * other.c + c * other.d,
    b * other.c + d * other.d,
    a * other.tx + c * other.ty + tx,
    b * other.tx + d * other.ty + ty,
  );

  Float64List get matrix4 => Float64List.fromList([
    a, b, 0, 0, //
    c, d, 0, 0, //
    0, 0, 1, 0, //
    tx, ty, 0, 1, //
  ]);
}

/// The transforms of a list, each with the arguments it takes at least and at most.
const List<(String, int, int)> _transformArguments = [
  ('matrix', 6, 6),
  ('translate', 1, 2),
  ('scale', 1, 2),
  ('rotate', 1, 3),
  ('skewX', 1, 1),
  ('skewY', 1, 1),
];

/// One transform of a list, its name, white space, and its arguments in parentheses, or `null`
/// where none stands next.
_Affine? _nextTransform(_SvgScanner scanner) {
  (String, int, int)? named;
  for (final candidate in _transformArguments) {
    if (scanner.skip(candidate.$1)) {
      named = candidate;
      break;
    }
  }
  if (named == null) return null;
  final (name, least, most) = named;
  scanner.skipWhiteSpace();
  if (!scanner.skip('(')) return null;
  scanner.skipWhiteSpace();
  final arguments = <double>[];
  while (arguments.length < most) {
    if (arguments.isNotEmpty) scanner.skipSeparator();
    final number = scanner.number();
    if (number == null) break;
    arguments.add(number);
  }
  scanner.skipWhiteSpace();
  if (!scanner.skip(')') ||
      arguments.length < least ||
      (name == 'rotate' && arguments.length == 2)) {
    return null;
  }
  final radians = arguments[0] * math.pi / 180;
  switch (name) {
    case 'matrix':
      return _Affine(
        arguments[0],
        arguments[1],
        arguments[2],
        arguments[3],
        arguments[4],
        arguments[5],
      );
    case 'translate':
      return _Affine(
        1,
        0,
        0,
        1,
        arguments[0],
        arguments.length > 1 ? arguments[1] : 0,
      );
    case 'scale':
      return _Affine(
        arguments[0],
        0,
        0,
        arguments.length > 1 ? arguments[1] : arguments[0],
        0,
        0,
      );
    case 'rotate':
      final cos = math.cos(radians);
      final sin = math.sin(radians);
      final rotation = _Affine(cos, sin, -sin, cos, 0, 0);
      if (arguments.length != 3) return rotation;
      // About a centre: moved to the origin, turned, and moved back.
      final (cx, cy) = (arguments[1], arguments[2]);
      return _Affine(
        1,
        0,
        0,
        1,
        cx,
        cy,
      ).times(rotation).times(_Affine(1, 0, 0, 1, -cx, -cy));
    case 'skewX':
      return _Affine(1, 0, math.tan(radians), 1, 0, 0);
    default:
      return _Affine(1, math.tan(radians), 0, 1, 0, 0);
  }
}

/// A length as a glyph's geometry states one: a number, past the white space at its ends, in
/// user units or in `px`, which are the same; `null` for anything else.
double? _svgLength(String written) {
  final scanner = _SvgScanner(written)..skipWhiteSpace();
  final number = scanner.number();
  if (number == null) return null;
  scanner
    ..skip('px')
    ..skipWhiteSpace();
  return scanner.isAtEnd ? number : null;
}

/// A polyline's or a polygon's points, coordinates separated by white space or a comma, up to
/// the first that is no number: an odd coordinate left over is dropped, as SVG draws a list in
/// error up to its error.
List<Offset> _svgPoints(String written) {
  final scanner = _SvgScanner(written)..skipWhiteSpace();
  final points = <Offset>[];
  while (true) {
    final x = scanner.number();
    if (x == null) break;
    scanner.skipSeparator();
    final y = scanner.number();
    if (y == null) break;
    points.add(Offset(x, y));
    scanner.skipSeparator();
  }
  return points;
}

const int _lowerM = 0x6d;
const int _lowerZ = 0x7a;
const int _lowerL = 0x6c;
const int _lowerH = 0x68;
const int _lowerV = 0x76;
const int _lowerC = 0x63;
const int _lowerS = 0x73;
const int _lowerQ = 0x71;
const int _lowerT = 0x74;
const int _lowerA = 0x61;
const int _upperM = 0x4d;
const int _upperL = 0x4c;

/// The outline SVG path data [data] draws, up to the command holding its first error, as SVG
/// draws a path in error: data that opens with no move draws nothing.
///
/// Every command of SVG 1.1 is read, absolute and relative: a move, whose further pairs are
/// lines, a line, a horizontal and a vertical line, a cubic and a quadratic curve and their smooth
/// forms, which reflect the control point of the curve before them where it is one of theirs, an
/// elliptical arc and a close. A command repeats over further arguments without being written
/// again. An arc is drawn as cubic curves of a quarter turn at most, its radii scaled up where
/// they cannot reach its end and taken without their sign, a line where a radius is 0, and nothing
/// where it ends where it starts. A path drawn after a close starts again where the closed one
/// started.
Path _svgPathData(String data) {
  final scanner = _SvgScanner(data);
  final path = Path();
  var current = Offset.zero;
  var start = Offset.zero;
  // The second control point of the cubic curve, or the control point of the quadratic curve,
  // drawn last, which a smooth curve after it reflects.
  Offset? lastCubic;
  Offset? lastQuadratic;
  int? command;
  var moved = false;
  var closed = false;

  while (true) {
    scanner.skipSeparator();
    if (scanner.isAtEnd) break;
    if (scanner.command() case final letter?) {
      command = letter;
    } else if (command != null && command | 0x20 != _lowerZ) {
      // A further argument repeats the command, a move's as a line.
      command = switch (command) {
        _upperM => _upperL,
        _lowerM => _lowerL,
        _ => command,
      };
    } else {
      break;
    }
    final letter = command;
    if (!moved && letter | 0x20 != _lowerM) break;
    final relative = letter >= _lowerA;
    final origin = current;
    Offset point((double, double) pair) => relative
        ? Offset(origin.dx + pair.$1, origin.dy + pair.$2)
        : Offset(pair.$1, pair.$2);
    Offset? cubic;
    Offset? quadratic;
    // What the command draws, from the current point, added once all of it is read.
    final List<void Function()> segment;
    switch (letter | 0x20) {
      case _lowerM:
        final pair = scanner.nextPair();
        if (pair == null) return path;
        final end = point(pair);
        path.moveTo(end.dx, end.dy);
        current = end;
        start = end;
        moved = true;
        closed = false;
        lastCubic = null;
        lastQuadratic = null;
        continue;
      case _lowerZ:
        path.close();
        current = start;
        closed = true;
        lastCubic = null;
        lastQuadratic = null;
        continue;
      case _lowerL:
        final pair = scanner.nextPair();
        if (pair == null) return path;
        final end = point(pair);
        segment = [() => path.lineTo(end.dx, end.dy)];
        current = end;
      case _lowerH:
        final x = scanner.nextNumber();
        if (x == null) return path;
        final end = Offset(relative ? origin.dx + x : x, origin.dy);
        segment = [() => path.lineTo(end.dx, end.dy)];
        current = end;
      case _lowerV:
        final y = scanner.nextNumber();
        if (y == null) return path;
        final end = Offset(origin.dx, relative ? origin.dy + y : y);
        segment = [() => path.lineTo(end.dx, end.dy)];
        current = end;
      case _lowerC:
        final first = scanner.nextPair();
        final second = first == null ? null : scanner.nextPair();
        final last = second == null ? null : scanner.nextPair();
        if (first == null || second == null || last == null) return path;
        final (control1, control2, end) = (
          point(first),
          point(second),
          point(last),
        );
        segment = [
          () => path.cubicTo(
            control1.dx,
            control1.dy,
            control2.dx,
            control2.dy,
            end.dx,
            end.dy,
          ),
        ];
        cubic = control2;
        current = end;
      case _lowerS:
        final second = scanner.nextPair();
        final last = second == null ? null : scanner.nextPair();
        if (second == null || last == null) return path;
        final (control2, end) = (point(second), point(last));
        final control1 = switch (lastCubic) {
          final Offset previous => _reflected(previous, origin),
          null => origin,
        };
        segment = [
          () => path.cubicTo(
            control1.dx,
            control1.dy,
            control2.dx,
            control2.dy,
            end.dx,
            end.dy,
          ),
        ];
        cubic = control2;
        current = end;
      case _lowerQ:
        final first = scanner.nextPair();
        final last = first == null ? null : scanner.nextPair();
        if (first == null || last == null) return path;
        final (control, end) = (point(first), point(last));
        segment = [
          () => path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy),
        ];
        quadratic = control;
        current = end;
      case _lowerT:
        final last = scanner.nextPair();
        if (last == null) return path;
        final end = point(last);
        final control = switch (lastQuadratic) {
          final Offset previous => _reflected(previous, origin),
          null => origin,
        };
        segment = [
          () => path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy),
        ];
        quadratic = control;
        current = end;
      case _lowerA:
        final arc = scanner.nextArc();
        if (arc == null) return path;
        final end = point(arc.end);
        segment = _arc(
          path,
          origin,
          end,
          arc.rx.abs(),
          arc.ry.abs(),
          arc.rotation,
          largeArc: arc.largeArc,
          sweep: arc.sweep,
        );
        current = end;
      default:
        return path;
    }
    // A drawing command after a close starts a path where the closed one started.
    if (closed) {
      path.moveTo(start.dx, start.dy);
      closed = false;
    }
    for (final draw in segment) {
      draw();
    }
    lastCubic = cubic;
    lastQuadratic = quadratic;
  }
  return path;
}

/// [point] reflected through [center].
Offset _reflected(Offset point, Offset center) =>
    Offset(2 * center.dx - point.dx, 2 * center.dy - point.dy);

/// The steps that add to [path] the elliptical arc from [start] to [end] as SVG lays one out
/// (SVG 1.1, appendix F.6), as cubic curves of a quarter turn at most.
List<void Function()> _arc(
  Path path,
  Offset start,
  Offset end,
  double radiusX,
  double radiusY,
  double degrees, {
  required bool largeArc,
  required bool sweep,
}) {
  if (start == end) return const [];
  var rx = radiusX;
  var ry = radiusY;
  if (rx <= 0 || ry <= 0) return [() => path.lineTo(end.dx, end.dy)];
  final phi = degrees * math.pi / 180;
  final cosPhi = math.cos(phi);
  final sinPhi = math.sin(phi);
  // The midpoint between the ends, in the ellipse's own axes.
  final dx = (start.dx - end.dx) / 2;
  final dy = (start.dy - end.dy) / 2;
  final x1 = cosPhi * dx + sinPhi * dy;
  final y1 = -sinPhi * dx + cosPhi * dy;
  // Radii too small to reach the end are scaled up until they do.
  final lambda = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry);
  if (lambda > 1) {
    rx *= math.sqrt(lambda);
    ry *= math.sqrt(lambda);
  }
  final numerator = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1;
  final denominator = rx * rx * y1 * y1 + ry * ry * x1 * x1;
  final coefficient =
      (largeArc == sweep ? -1 : 1) *
      math.sqrt(math.max(numerator, 0) / denominator);
  final centerX1 = coefficient * rx * y1 / ry;
  final centerY1 = -coefficient * ry * x1 / rx;
  final center = Offset(
    cosPhi * centerX1 - sinPhi * centerY1 + (start.dx + end.dx) / 2,
    sinPhi * centerX1 + cosPhi * centerY1 + (start.dy + end.dy) / 2,
  );
  final startAngle = math.atan2((y1 - centerY1) / ry, (x1 - centerX1) / rx);
  final endAngle = math.atan2((-y1 - centerY1) / ry, (-x1 - centerX1) / rx);
  var sweepAngle = endAngle - startAngle;
  if (sweep && sweepAngle < 0) {
    sweepAngle += 2 * math.pi;
  } else if (!sweep && sweepAngle > 0) {
    sweepAngle -= 2 * math.pi;
  }
  // A point of the unit circle, on the ellipse.
  Offset onEllipse(double x, double y) => Offset(
    center.dx + cosPhi * rx * x - sinPhi * ry * y,
    center.dy + sinPhi * rx * x + cosPhi * ry * y,
  );
  final pieces = math.max(1, (sweepAngle.abs() / (math.pi / 2)).ceil());
  final step = sweepAngle / pieces;
  final handle = 4 / 3 * math.tan(step / 4);
  final steps = <void Function()>[];
  var angle = startAngle;
  for (var piece = 0; piece < pieces; piece += 1) {
    final next = angle + step;
    final control1 = onEllipse(
      math.cos(angle) - handle * math.sin(angle),
      math.sin(angle) + handle * math.cos(angle),
    );
    final control2 = onEllipse(
      math.cos(next) + handle * math.sin(next),
      math.sin(next) - handle * math.cos(next),
    );
    // The last piece ends where the arc does, never where rounding leaves it.
    final to = piece == pieces - 1
        ? end
        : onEllipse(math.cos(next), math.sin(next));
    steps.add(
      () => path.cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        to.dx,
        to.dy,
      ),
    );
    angle = next;
  }
  return steps;
}

/// An arc's arguments: its radii, the rotation of its axes in degrees, its two flags and its end.
typedef _ArcArguments = ({
  double rx,
  double ry,
  double rotation,
  bool largeArc,
  bool sweep,
  (double, double) end,
});

/// A scanner of the numbers, flags and command letters of SVG's attribute grammars, reading code
/// unit by code unit, since every character they hold is ASCII.
final class _SvgScanner {
  _SvgScanner(this._text);

  final String _text;
  int _at = 0;

  static const String _commands = 'MmZzLlHhVvCcSsQqTtAa';

  /// Whether every code unit was read.
  bool get isAtEnd => _at >= _text.length;

  int get _unit => _text.codeUnitAt(_at);

  /// Reads past SVG's white space: a space, a tab, a line feed, a form feed and a carriage
  /// return.
  void skipWhiteSpace() {
    while (!isAtEnd &&
        (_unit == 0x20 ||
            _unit == 0x09 ||
            _unit == 0x0a ||
            _unit == 0x0c ||
            _unit == 0x0d)) {
      _at += 1;
    }
  }

  /// Reads past white space with at most one comma in it.
  void skipSeparator() {
    skipWhiteSpace();
    if (!isAtEnd && _unit == 0x2c) {
      _at += 1;
      skipWhiteSpace();
    }
  }

  /// Reads past [word] where the text spells it next, and tells whether it did.
  bool skip(String word) {
    if (!_text.startsWith(word, _at)) return false;
    _at += word.length;
    return true;
  }

  /// The letter of a path command where one stands next.
  int? command() {
    if (isAtEnd || !_commands.contains(_text[_at])) return null;
    final letter = _unit;
    _at += 1;
    return letter;
  }

  /// An arc's flag, `0` or `1`, where one stands next.
  bool? flag() {
    if (isAtEnd || (_unit != 0x30 && _unit != 0x31)) return null;
    final set = _unit == 0x31;
    _at += 1;
    return set;
  }

  /// A number past the separator before it, where one stands next.
  double? nextNumber() {
    skipSeparator();
    return number();
  }

  /// Two numbers past the separator before each.
  (double, double)? nextPair() {
    final x = nextNumber();
    if (x == null) return null;
    final y = nextNumber();
    if (y == null) return null;
    return (x, y);
  }

  /// An arc's arguments past the separator before each.
  _ArcArguments? nextArc() {
    final rx = nextNumber();
    final ry = rx == null ? null : nextNumber();
    final rotation = ry == null ? null : nextNumber();
    if (rx == null || ry == null || rotation == null) return null;
    skipSeparator();
    final largeArc = flag();
    if (largeArc == null) return null;
    skipSeparator();
    final sweep = flag();
    if (sweep == null) return null;
    final end = nextPair();
    if (end == null) return null;
    return (
      rx: rx,
      ry: ry,
      rotation: rotation,
      largeArc: largeArc,
      sweep: sweep,
      end: end,
    );
  }

  /// A number where one stands next: a sign, digits with at most one decimal point and a digit on
  /// one side of it at least, then an exponent where `e` is followed by digits.
  ///
  /// The text stays unread where no number stands next.
  double? number() {
    final from = _at;
    var cursor = _at;
    int digits() {
      final first = cursor;
      while (cursor < _text.length &&
          _text.codeUnitAt(cursor) >= 0x30 &&
          _text.codeUnitAt(cursor) <= 0x39) {
        cursor += 1;
      }
      return cursor - first;
    }

    bool signAt(int index) =>
        index < _text.length &&
        (_text.codeUnitAt(index) == 0x2b || _text.codeUnitAt(index) == 0x2d);

    if (signAt(cursor)) cursor += 1;
    final whole = digits();
    var fraction = 0;
    if (cursor < _text.length && _text.codeUnitAt(cursor) == 0x2e) {
      cursor += 1;
      fraction = digits();
    }
    if (whole + fraction == 0) return null;
    final mantissaEnd = cursor;
    if (cursor < _text.length && _text.codeUnitAt(cursor) | 0x20 == 0x65) {
      cursor += 1;
      if (signAt(cursor)) cursor += 1;
      if (digits() == 0) cursor = mantissaEnd;
    }
    // Dart reads neither a bare trailing point nor a leading one with no digit before it, so the
    // mantissa is written out in full before it is read.
    var mantissa = _text.substring(from, mantissaEnd);
    if (fraction == 0 && mantissa.endsWith('.')) {
      mantissa = mantissa.substring(0, mantissa.length - 1);
    }
    final written = '$mantissa${_text.substring(mantissaEnd, cursor)}';
    final value = double.tryParse(written);
    if (value == null || !value.isFinite) return null;
    _at = cursor;
    return value;
  }
}
