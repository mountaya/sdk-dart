import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The paint of an itinerary's stroke and of the casing beneath it, the one
/// group `itineraryStrokeStyle` reads for every stroke, so an itinerary drawn
/// from data, a directions answer and a draft are stroked alike.
///
/// A consumer changes it on a copy of `MapPaint.standard.itinerary` through [copyWith]. A colour
/// is a literal MapLibre parses and a width is in pixels. Two are equal where
/// they hold the same values, each number as every Geo value compares one.
final class ItineraryPaint {
  const ItineraryPaint._({
    required this.casingColor,
    required this.casingOpacity,
    required this.casingWidthStops,
    required this.dashArray,
    required this.dashedOpacity,
    required this.lineWidthStops,
  });

  /// The colour of the casing beneath the stroke, which keeps a line legible
  /// over relief.
  final String casingColor;

  /// The opacity the casing paints at, from 0 to 1.
  final double casingOpacity;

  /// The casing's width table, a flat list of zoom and width pairs interpolated
  /// linearly on zoom, wider than the stroke's at every stop as shipped.
  final List<double> casingWidthStops;

  /// The dash a provisional stroke paints in, its lengths alternately drawn and
  /// skipped, in line widths.
  final List<double> dashArray;

  /// The opacity a provisional stroke paints at, from 0 to 1, so it reads as
  /// secondary beside a solid one.
  final double dashedOpacity;

  /// The stroke's width table, a flat list of zoom and width pairs interpolated
  /// linearly on zoom.
  final List<double> lineWidthStops;

  /// This paint with each member given in place of its own, every other kept;
  /// a list given replaces the one held whole.
  ItineraryPaint copyWith({
    String? casingColor,
    double? casingOpacity,
    List<double>? casingWidthStops,
    List<double>? dashArray,
    double? dashedOpacity,
    List<double>? lineWidthStops,
  }) => ItineraryPaint._(
    casingColor: casingColor ?? this.casingColor,
    casingOpacity: casingOpacity ?? this.casingOpacity,
    casingWidthStops: _held(casingWidthStops) ?? this.casingWidthStops,
    dashArray: _held(dashArray) ?? this.dashArray,
    dashedOpacity: dashedOpacity ?? this.dashedOpacity,
    lineWidthStops: _held(lineWidthStops) ?? this.lineWidthStops,
  );

  static List<double>? _held(List<double>? list) =>
      list == null ? null : List.unmodifiable(list);

  @override
  bool operator ==(Object other) =>
      other is ItineraryPaint &&
      other.casingColor == casingColor &&
      geoEquals(other.casingOpacity, casingOpacity) &&
      geoEquals(other.casingWidthStops, casingWidthStops) &&
      geoEquals(other.dashArray, dashArray) &&
      geoEquals(other.dashedOpacity, dashedOpacity) &&
      geoEquals(other.lineWidthStops, lineWidthStops);

  @override
  int get hashCode => Object.hash(
    casingColor,
    geoHash(casingOpacity),
    geoHash(casingWidthStops),
    geoHash(dashArray),
    geoHash(dashedOpacity),
    geoHash(lineWidthStops),
  );

  @override
  String toString() =>
      'ItineraryPaint(casingColor: $casingColor, '
      'casingOpacity: $casingOpacity, casingWidthStops: $casingWidthStops, '
      'dashArray: $dashArray, dashedOpacity: $dashedOpacity, '
      'lineWidthStops: $lineWidthStops)';
}

/// The paint as the contract ships it, which `MapPaint.standard` holds as its `itinerary`: a line 2
/// pixels wide at zooms 7 and 10, 3 at 13 and 5 at 16, over a white casing 2 pixels wider at every
/// stop at an opacity of 0.9, and a provisional stroke dashed two widths on and two off at 0.6.
@internal
const ItineraryPaint shippedItineraryPaint = ItineraryPaint._(
  casingColor: '#ffffff',
  casingOpacity: 0.9,
  casingWidthStops: [7, 4, 10, 4, 13, 5, 16, 7],
  dashArray: [2, 2],
  dashedOpacity: 0.6,
  lineWidthStops: [7, 2, 10, 2, 13, 3, 16, 5],
);
