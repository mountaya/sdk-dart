import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:mountaya_geo/mountaya_geo.dart' show GlyphSet;

import '../../map/contracts/marker_pin.dart';
import '../../map/rules/describe_marker_sprite.dart';
import '../../map/rules/read_marker_image_id.dart';
import '../../map/rules/read_road_access_stripe_image_id.dart';
import '../../map/rules/road_access_stripe_pattern.dart';
import '../rules/paint_marker_pin.dart';
import '../rules/paint_marker_sprite.dart';
import '../rules/paint_stripe_pattern.dart';

/// The openings of the image ids the map answers: a restricted stretch's
/// stripes and the marker sprites of a waypoint and of a point of interest.
const List<String> _answeredPrefixes = [
  roadAccessStripeImagePrefix,
  ...markerImagePrefixes,
];

/// The images the live style holds that the map drew for it: the marker
/// sprites and the stripe tiles its layers name, and the pins of its markers.
///
/// `maplibre_gl` reports no image a style names and lacks, so the map cannot
/// answer one as MapLibre asks for it, as both native SDKs do
/// (`map.icons.missing-image`). The renderer adds instead, before MapLibre
/// asks, every image a layer names that the map answers: an id written in a
/// layer's paint or layout, a literal of an expression included, an id a
/// GeoJSON feature the map draws holds in a property, and an id a layer's
/// expression builds from a feature's properties, read off the features of
/// the source as MapLibre loads them ([idBuiltBy]). Each is the stripe tile
/// of the restricted stretch's kind the id names
/// (`map.icons.stripe-pattern`) or the marker sprite the id names, drawn from
/// [glyphs] (`map.icons.marker-sprite`); any other id is left missing, as
/// MapLibre leaves it.
///
/// Each image is painted at [pixelRatio] device pixels a logical pixel and
/// handed to [add] once a style, which [reset] forgets as a style loads. It
/// is driven from the isolate the map is.
final class StyleImagesEngine {
  /// Images for a style drawn with [glyphs], handed to [add].
  StyleImagesEngine({
    required this.glyphs,
    required this.add,
    this.pixelRatio = 1,
  });

  /// The glyph set the marker sprites are drawn from.
  final GlyphSet glyphs;

  /// What adds an image to the live style under an id, from its PNG and the
  /// device pixels it holds a logical pixel: `addImage`.
  final Future<void> Function(String id, Uint8List png, double pixelRatio) add;

  /// How many device pixels the images hold a logical pixel.
  double pixelRatio;

  final Set<String> _added = {};
  int _style = 0;

  /// The ids the live style was handed an image under.
  Set<String> get added => Set.unmodifiable(_added);

  /// Forgets every image handed over, as a new style holds none of them.
  void reset() {
    _style += 1;
    _added.clear();
  }

  /// Hands the live style the image of each of [ids] the map answers and has
  /// not handed it yet.
  void ensure(Iterable<String> ids) {
    for (final id in ids) {
      if (_added.contains(id)) continue;
      final painter = _painterOf(id);
      if (painter == null) continue;
      _added.add(id);
      unawaited(_render(id, painter.$1, painter.$2));
    }
  }

  /// Hands the live style [pin] under [id], painted on [accent] where it
  /// names no colour of its own, where it has not handed it yet.
  void ensurePin(String id, MarkerPin pin, ui.Color accent) {
    if (_added.contains(id)) return;
    _added.add(id);
    unawaited(
      _render(
        id,
        pin.diameter,
        (canvas) => paintMarkerPin(canvas, pin, accent, glyphs),
      ),
    );
  }

  /// The side of the image [id] names and how it is painted, or `null` for
  /// an id the map leaves missing.
  (double, void Function(ui.Canvas))? _painterOf(String id) {
    if (readRoadAccessStripeImageId(id) case final kind?) {
      final pattern = roadAccessStripePattern(kind);
      return (pattern.size, (canvas) => paintStripePattern(canvas, pattern));
    }
    final named = readMarkerImageId(id, glyphs);
    if (named == null) return null;
    final sprite = describeMarkerSprite(named.glyph, named.color, glyphs);
    if (sprite == null) return null;
    return (
      sprite.size,
      (canvas) => paintMarkerSprite(canvas, sprite, named.glyph, glyphs),
    );
  }

  Future<void> _render(
    String id,
    double side,
    void Function(ui.Canvas) paint,
  ) async {
    final style = _style;
    final ratio = pixelRatio;
    final pixels = (side * ratio).ceil();
    if (pixels <= 0) return;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)..scale(ratio);
    paint(canvas);
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(pixels, pixels);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null || style != _style) return;
      await add(id, bytes.buffer.asUint8List(), ratio);
    } on Object {
      // A style gone, or a map disposed, before the image landed takes none;
      // the next style is handed its images again.
      if (style == _style) _added.remove(id);
    } finally {
      picture.dispose();
    }
  }

  @override
  String toString() => 'StyleImagesEngine(${_added.length} added)';
}

/// Every text [json] holds that opens with an id the map answers, read
/// through every list and object it holds: the ids a layer names in its
/// paint or layout, literals of expressions included, or a feature holds in
/// its properties.
Set<String> answeredIdsIn(Object? json) {
  final ids = <String>{};
  void read(Object? value) {
    switch (value) {
      case final String text:
        if (_answeredPrefixes.any(text.startsWith)) ids.add(text);
      case final List<Object?> items:
        items.forEach(read);
      case final Map<Object?, Object?> members:
        members.values.forEach(read);
    }
  }

  read(json);
  return ids;
}

/// The image id [expression] builds for a feature of [properties], or
/// `null` where it builds none this reads: a text, `get`, `coalesce`,
/// `concat`, `downcase`, `upcase`, `slice`, `to-string` and `match` over
/// them, the expressions an image id is built with by the Tile API's
/// layers.
String? idBuiltBy(Object? expression, Map<String, Object?> properties) {
  final value = _evaluate(expression, properties);
  return value is String ? value : null;
}

/// What [expression] answers for a feature of [properties], or `null` where
/// it answers nothing this reads.
Object? _evaluate(Object? expression, Map<String, Object?> properties) {
  if (expression is String || expression is num || expression is bool) {
    return expression;
  }
  if (expression is! List<Object?> || expression.isEmpty) return null;
  final operator = expression[0];
  final arguments = expression.sublist(1);
  Object? at(int index) =>
      index < arguments.length ? _evaluate(arguments[index], properties) : null;
  switch (operator) {
    case 'literal':
      return arguments.isEmpty ? null : arguments[0];
    case 'get':
      return arguments.length == 1 && arguments[0] is String
          ? properties[arguments[0]]
          : null;
    case 'coalesce':
      for (var index = 0; index < arguments.length; index += 1) {
        if (at(index) case final value?) return value;
      }
      return null;
    case 'concat':
      final buffer = StringBuffer();
      for (var index = 0; index < arguments.length; index += 1) {
        final value = at(index);
        if (value == null) return null;
        buffer.write(
          value is double && value == value.truncateToDouble()
              ? value.toInt()
              : value,
        );
      }
      return buffer.toString();
    case 'downcase':
      return switch (at(0)) {
        final String text => text.toLowerCase(),
        _ => null,
      };
    case 'upcase':
      return switch (at(0)) {
        final String text => text.toUpperCase(),
        _ => null,
      };
    case 'to-string':
      return at(0)?.toString();
    case 'slice':
      final text = at(0);
      final start = at(1);
      final end = arguments.length > 2 ? at(2) : null;
      if (text is! String || start is! num) return null;
      final from = start.toInt().clamp(0, text.length);
      final to = end is num
          ? end.toInt().clamp(from, text.length)
          : text.length;
      return text.substring(from, to);
    case 'match':
      if (arguments.length < 2) return null;
      final input = at(0);
      for (var index = 1; index + 1 < arguments.length; index += 2) {
        final label = arguments[index];
        final matches = label is List<Object?>
            ? label.contains(input)
            : label == input;
        if (matches) return at(index + 1);
      }
      return arguments.length.isEven ? at(arguments.length - 1) : null;
    default:
      return null;
  }
}
