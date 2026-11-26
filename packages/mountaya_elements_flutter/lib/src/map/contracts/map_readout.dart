import 'package:meta/meta.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show ReadoutPoi, ReadoutZone, TerrainReading;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The readout open on a map (`map.readout.open`): the [position] a
/// right-click or a long press opened it at, the [point] of the canvas it was
/// pressed at, the [zoom] the camera stood at, what the map drew there, the
/// topmost point of interest [poi] and zone [zone] and the band of the
/// classic overlay, [bandMin] and [bandMax], and the [terrain] read off the
/// elevation tiles once every tile it needs has answered.
///
/// It holds too what the band was read under as it opened, the classic
/// [overlay] drawn and the [layersManifest] that names it, so the readout names
/// the overlay its band was read off whatever the map draws after. The band is
/// read once, as the readout opens, as both native SDKs read it; the moment
/// beside it is the one the map shows while the readout stands, its pin
/// `MapState.instant` read as the card is drawn and never held here.
///
/// The readout lays its rows out from it through Geo's `readoutRows`. Two are
/// equal where every member is, each compared as every Geo value compares.
@immutable
final class MapReadout {
  /// The readout opened at [position].
  const MapReadout({
    required this.position,
    required this.point,
    required this.zoom,
    this.poi,
    this.zone,
    this.bandMin,
    this.bandMax,
    this.terrain,
    this.overlay,
    this.layersManifest,
  });

  /// The place pressed, `[longitude, latitude]`.
  final List<double> position;

  /// The point of the canvas pressed, `[x, y]` in logical pixels.
  final List<double> point;

  /// The camera's zoom as the readout opened.
  final double zoom;

  /// The topmost point of interest the map drew at the point, or `null`.
  final ReadoutPoi? poi;

  /// The topmost zone the map drew at the point, or `null`.
  final ReadoutZone? zone;

  /// The lower bound of the band the classic overlay draws at the point, its
  /// first feature's `minValue`, or `null`.
  final double? bandMin;

  /// The upper bound of that band, its `maxValue`, or `null`.
  final double? bandMax;

  /// The terrain at [position], or `null` until every tile it needs has
  /// answered, below the detail zoom, and where a tile failed.
  final TerrainReading? terrain;

  /// The slug of the classic overlay the map drew as the readout opened, whose
  /// band [bandMin] and [bandMax] are, or `null` where it drew none.
  final String? overlay;

  /// The layers catalogue the map held as the readout opened, which names
  /// [overlay] in a reader's language, or `null` where it held none.
  final tile_schema.Layers? layersManifest;

  /// This readout with [terrain] read.
  MapReadout withTerrain(TerrainReading? terrain) => MapReadout(
    position: position,
    point: point,
    zoom: zoom,
    poi: poi,
    zone: zone,
    bandMin: bandMin,
    bandMax: bandMax,
    terrain: terrain,
    overlay: overlay,
    layersManifest: layersManifest,
  );

  @override
  bool operator ==(Object other) =>
      other is MapReadout &&
      geoEquals(other.position, position) &&
      geoEquals(other.point, point) &&
      geoEquals(other.zoom, zoom) &&
      other.poi == poi &&
      other.zone == zone &&
      geoEquals(other.bandMin, bandMin) &&
      geoEquals(other.bandMax, bandMax) &&
      other.terrain == terrain &&
      other.overlay == overlay &&
      other.layersManifest == layersManifest;

  @override
  int get hashCode => Object.hash(
    geoHash(position),
    geoHash(point),
    geoHash(zoom),
    poi,
    zone,
    geoHash(bandMin),
    geoHash(bandMax),
    terrain,
    overlay,
    layersManifest,
  );

  @override
  String toString() =>
      'MapReadout(position: $position, point: $point, zoom: $zoom, poi: $poi, '
      'zone: $zone, bandMin: $bandMin, bandMax: $bandMax, terrain: $terrain, '
      'overlay: $overlay)';
}
