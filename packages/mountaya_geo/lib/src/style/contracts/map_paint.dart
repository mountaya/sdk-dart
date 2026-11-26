import '../../geodesy/rules/geo_equals.dart';
import '../../i18n/rules/is_prototype_member_name.dart';
import '../../layers/rules/tile_layer_rank.dart';
import 'itinerary_paint.dart';
import 'segment_paint.dart';

/// How a map paints what it draws above its base map: an itinerary's stroke and
/// the casing beneath it (`geo.style.itinerary-stroke`), the rank each tile
/// source layer draws at (`geo.layers.order`), and the colours a segment is
/// drawn in (`geo.style.segment-colors`).
///
/// A consumer restyles a map by copying [standard], the paint as the contract
/// ships it (`geo.style.map-paint`), with the members it changes:
/// `MapPaint.standard.copyWith(itinerary:
/// MapPaint.standard.itinerary.copyWith(casingColor: '#1b1b1b'))` changes the
/// casing's colour and leaves every other value as shipped, a list given
/// replaces the shipped one whole, and `layerRanks: {...paint.layerRanks,
/// 'acme_avalanche': 40}` adds a band and keeps every shipped one. Its
/// constructor is private, so a member the contract adds later breaks no
/// caller.
///
/// Two are equal where they hold the same values, each number as every Geo
/// value compares one.
final class MapPaint {
  const MapPaint._({
    required this.itinerary,
    required this.layerRanks,
    required this.segments,
  });

  /// The paint as the contract ships it: the itinerary's stroke and casing, the
  /// ranks each tile source layer Mountaya draws from takes,
  /// [tileSourceLayerRanks], and the segments' colours, `defaultSegmentColor`
  /// and `livelyPalette`.
  ///
  /// Its [itinerary] and [segments] are where a consumer reads either group as
  /// shipped.
  static final MapPaint standard = MapPaint._(
    itinerary: shippedItineraryPaint,
    layerRanks: tileSourceLayerRanks,
    segments: shippedSegmentPaint,
  );

  /// The paint of an itinerary's stroke and of its casing.
  final ItineraryPaint itinerary;

  /// The rank each tile source layer's layers draw at, by the source layer's
  /// name: a band added draws a consumer's own tiles where it says, and a
  /// source layer the table does not name draws as an overlay.
  final Map<String, int> layerRanks;

  /// The colours a segment is drawn in.
  final SegmentPaint segments;

  /// This paint with each member given in place of its own, every other kept;
  /// [layerRanks] given replaces the table held whole, but a band keyed
  /// `__proto__`, `constructor` or `prototype`, which is left out, as the
  /// first SDK's merge leaves out a member every JavaScript object has.
  MapPaint copyWith({
    ItineraryPaint? itinerary,
    Map<String, int>? layerRanks,
    SegmentPaint? segments,
  }) => MapPaint._(
    itinerary: itinerary ?? this.itinerary,
    layerRanks: layerRanks == null
        ? this.layerRanks
        : Map.unmodifiable({
            for (final MapEntry(:key, :value) in layerRanks.entries)
              if (!isPrototypeMemberName(key)) key: value,
          }),
    segments: segments ?? this.segments,
  );

  @override
  bool operator ==(Object other) =>
      other is MapPaint &&
      other.itinerary == itinerary &&
      geoEquals(other.layerRanks, layerRanks) &&
      other.segments == segments;

  @override
  int get hashCode => Object.hash(itinerary, geoHash(layerRanks), segments);

  @override
  String toString() =>
      'MapPaint(itinerary: $itinerary, layerRanks: $layerRanks, '
      'segments: $segments)';
}
