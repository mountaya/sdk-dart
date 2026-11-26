import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The Mountaya watermark a map draws (`geo.organization.watermark`): the
/// artwork [drawing] of the contract's glyph table, in a frame [width] by
/// [height] logical pixels whose top-left corner is [left] and [top] from the
/// top-left corner of the map's safe area, the part of the map the device
/// leaves visible, linking to [href] and labelled by the word [label].
///
/// Two are equal where every member is, a number compared as every Geo value
/// compares one.
@immutable
final class Watermark {
  /// The mark of [drawing] in its frame, linking to [href].
  const Watermark({
    required this.drawing,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.href,
    required this.label,
  });

  /// The name of the drawing in `GlyphDrawing.artwork`, `watermark`.
  final String drawing;

  /// The frame's left edge from the safe area's, in logical pixels.
  final double left;

  /// The frame's top edge from the safe area's, in logical pixels.
  final double top;

  /// The frame's width, in logical pixels.
  final double width;

  /// The frame's height, in logical pixels, as the drawing's box proportions
  /// it.
  final double height;

  /// Mountaya's site in the reader's language, which a press opens outside
  /// the application.
  final String href;

  /// The path of the word the mark is labelled by for assistive technology,
  /// `watermark.label`.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is Watermark &&
      other.drawing == drawing &&
      geoEquals(other.left, left) &&
      geoEquals(other.top, top) &&
      geoEquals(other.width, width) &&
      geoEquals(other.height, height) &&
      other.href == href &&
      other.label == label;

  @override
  int get hashCode => Object.hash(
    drawing,
    geoHash(left),
    geoHash(top),
    geoHash(width),
    geoHash(height),
    href,
    label,
  );

  @override
  String toString() =>
      'Watermark(drawing: $drawing, left: $left, top: $top, width: $width, '
      'height: $height, href: $href, label: $label)';
}
