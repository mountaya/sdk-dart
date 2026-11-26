import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import '../rules/segment_color_at.dart';

/// The colours a segment is drawn in, the part of a `MapPaint`
/// `geo.style.segment-colors` reads.
///
/// A consumer changes it on a copy of `MapPaint.standard.segments` through [copyWith]. Two are
/// equal where they hold the same colours.
final class SegmentPaint {
  const SegmentPaint._({required this.defaultColor, required this.palette});

  /// The colour a segment that carries none of its own is drawn in.
  final String defaultColor;

  /// The wheel a segment's colour is read from, in order around the hue
  /// circle, which `segmentColorAt` and `assignDistinctColors` take.
  final List<String> palette;

  /// This paint with each member given in place of its own, every other kept;
  /// a [palette] given replaces the one held whole.
  SegmentPaint copyWith({String? defaultColor, List<String>? palette}) =>
      SegmentPaint._(
        defaultColor: defaultColor ?? this.defaultColor,
        palette: palette == null ? this.palette : List.unmodifiable(palette),
      );

  @override
  bool operator ==(Object other) =>
      other is SegmentPaint &&
      other.defaultColor == defaultColor &&
      geoEquals(other.palette, palette);

  @override
  int get hashCode => Object.hash(defaultColor, geoHash(palette));

  @override
  String toString() =>
      'SegmentPaint(defaultColor: $defaultColor, palette: $palette)';
}

/// The colours as the contract ships them, which `MapPaint.standard` holds as its `segments`:
/// [defaultSegmentColor] and [livelyPalette].
@internal
const SegmentPaint shippedSegmentPaint = SegmentPaint._(
  defaultColor: defaultSegmentColor,
  palette: livelyPalette,
);
