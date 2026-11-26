import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../format/rules/format_lng_lat.dart';
import '../../layers/rules/poi_category_of.dart';
import '../../profile/rules/slope_ramp_color.dart';
import '../../search/contracts/search_label.dart';
import '../../search/contracts/search_label_kind.dart';
import '../../search/contracts/search_wording.dart';
import '../../search/rules/title_case.dart';
import '../../terrain/contracts/terrain_reading.dart';
import '../../terrain/rules/aspect_cardinal.dart';
import '../contracts/readout_band.dart';
import '../contracts/readout_measure.dart';
import '../contracts/readout_overlay.dart';
import '../contracts/readout_poi.dart';
import '../contracts/readout_reading.dart';
import '../contracts/readout_reading_kind.dart';
import '../contracts/readout_row.dart';
import '../contracts/readout_window.dart';
import '../contracts/readout_zone.dart';

/// The zoom from which a readout states the point of interest, the terrain
/// and the zone, and below which it notes that zooming in shows more.
const double readoutDetailZoom = 13;

/// The places each coordinate of a copied pair is written to.
const int readoutCopyDecimals = 5;

/// How each vector overlay's band is written, by the overlay's slug: a
/// temperature as a temperature, a humidity as a humidity, a snowfall and a
/// snow depth, given in meters, as a snowfall, a visibility as a distance,
/// and a wind as a speed per time whatever the reader's pace, since a wind is
/// no travel rate.
const Map<String, ReadoutBand> overlayReadouts = {
  'humidity': ReadoutBand(measure: ReadoutMeasure.humidity),
  'snowdepth': ReadoutBand(measure: ReadoutMeasure.snowfall, scale: 100),
  'snowfall-daily': ReadoutBand(measure: ReadoutMeasure.snowfall),
  'snowfall-hourly': ReadoutBand(measure: ReadoutMeasure.snowfall),
  'temperature-actual': ReadoutBand(measure: ReadoutMeasure.temperature),
  'temperature-perceived': ReadoutBand(measure: ReadoutMeasure.temperature),
  'temperature-soil': ReadoutBand(measure: ReadoutMeasure.temperature),
  'visibility': ReadoutBand(measure: ReadoutMeasure.distance),
  'wind': ReadoutBand(
    measure: ReadoutMeasure.speed,
    pace: rest_schema.UnitPace.perTime,
  ),
};

/// The colour each level of a zone is drawn in, by the level as its tile
/// writes it.
const Map<rest_schema.ZoneLevel, String> zoneLevelColors = {
  rest_schema.ZoneLevel.danger: '#f03e3e',
  rest_schema.ZoneLevel.info: '#1c7ed6',
  rest_schema.ZoneLevel.resolved: '#37b24d',
  rest_schema.ZoneLevel.warning: '#f59f00',
};

/// The level whose colour a level the table does not name is drawn in.
const rest_schema.ZoneLevel zoneLevelFallback = rest_schema.ZoneLevel.info;

/// The milliseconds in a second.
const int _millisecondsPerSecond = 1000;

/// What the readout a right-click or a long press opens at [position],
/// `[longitude, latitude]`, with the camera at [zoom], states, in order and
/// each only where the map holds it (`geo.readout.rows`).
///
/// At [readoutDetailZoom] and above, the point of interest [poi], its name,
/// its category read through `poiCategoryOf` and its label, the reader's word
/// for the category as [wording] resolves a `poiCategory`, its English title
/// where it resolves none, and the tile's own category titled where the table
/// names none. At any zoom, the band of the classic [overlay] at the point,
/// for a vector overlay [overlayReadouts] names with a name and a bound,
/// [bandMin] or [bandMax], that is a finite number: its values in the
/// measure's unit, scaled where the table states it, the two where they
/// differ under `readout.overlayRange` and else the one, with the moment
/// [instant] under `readout.overlayTime`. At the detail zoom, the [terrain]'s
/// altitude, slope and aspect, each only where the reading states it, the
/// slope beside its colour on the profile's ascent ramp and the aspect beside
/// its direction's word. The moment alone for a vector overlay whose band is
/// not stated. The coordinates, always, as `formatLngLat` writes them, with
/// the pair a copy writes, [readoutCopy]. Below the detail zoom, a note to
/// zoom in. At the detail zoom, the [zone], its name and description, its
/// level with its word and colour, a level [zoneLevelColors] does not name
/// shown as it is written in the [zoneLevelFallback]'s colour, and its
/// window, each bound from Unix seconds.
///
/// A map's readout holds no place link, no waypoint action and no
/// street-level view: those are the studio's, the editor's and the embed
/// page's own.
List<ReadoutRow> readoutRows({
  required List<double> position,
  required double zoom,
  TerrainReading? terrain,
  ReadoutPoi? poi,
  ReadoutZone? zone,
  ReadoutOverlay? overlay,
  double? bandMin,
  double? bandMax,
  DateTime? instant,
  SearchWording wording = const SearchWording(),
}) {
  final detail = zoom >= readoutDetailZoom;
  final rows = <ReadoutRow>[];
  if (detail && poi != null) rows.add(_poiRow(poi, wording));
  final band = _bandRow(overlay, bandMin, bandMax, instant);
  if (band != null) rows.add(band);
  if (detail && terrain != null) rows.add(_terrainRow(terrain));
  if (band == null && overlay != null && overlay.vector && instant != null) {
    rows.add(ReadoutInstantRow(moment: instant));
  }
  rows.add(
    ReadoutCoordinatesRow(
      text: formatLngLat(position) ?? '',
      copy: readoutCopy(position),
    ),
  );
  if (!detail) rows.add(const ReadoutZoomInRow());
  if (detail && zone != null) rows.add(_zoneRow(zone));
  return rows;
}

/// The pair a readout's copy writes for [position], `[longitude, latitude]`:
/// the latitude then the longitude, each its binary value rounded to
/// [readoutCopyDecimals] places half away from zero, with a point, no grouping,
/// a minus sign before a negative value and none before one that rounds to
/// zero, joined by a comma and a space, so another map, a device or a
/// spreadsheet reads it back.
///
/// The empty text where [position] holds no longitude and latitude.
String readoutCopy(List<double> position) {
  if (position.length < 2) return '';
  return '${_copied(position[1])}, ${_copied(position[0])}';
}

String _copied(double value) {
  if (!value.isFinite) return '$value';
  final digits = value.abs().toStringAsFixed(readoutCopyDecimals);
  final rounds = digits.codeUnits.any((unit) => unit > 0x30 && unit <= 0x39);
  return value < 0 && rounds ? '-$digits' : digits;
}

ReadoutPoiRow _poiRow(ReadoutPoi poi, SearchWording wording) {
  final category = poiCategoryOf(poi.category);
  return ReadoutPoiRow(
    name: poi.name.isEmpty ? null : poi.name,
    category: category,
    label: category == null
        ? titleCase(poi.category)
        : wordFor(
            SearchLabel(kind: SearchLabelKind.poiCategory, value: category),
            titleCase(category.toLowerCase()),
            wording,
          ),
  );
}

ReadoutBandRow? _bandRow(
  ReadoutOverlay? overlay,
  double? bandMin,
  double? bandMax,
  DateTime? instant,
) {
  if (overlay == null || !overlay.vector || overlay.name.isEmpty) return null;
  final band = overlayReadouts[overlay.slug];
  if (band == null) return null;
  final bounds = [
    for (final bound in [bandMin, bandMax])
      if (bound != null && bound.isFinite) bound * band.scale,
  ];
  if (bounds.isEmpty) return null;
  final two = bounds.length == 2 && bounds[0] != bounds[1];
  return ReadoutBandRow(
    overlay: overlay.name,
    measure: band.measure,
    pace: band.pace,
    values: two ? bounds : [bounds.first],
    word: two ? 'readout.overlayRange' : null,
    time: instant == null ? null : ReadoutInstantRow(moment: instant),
  );
}

ReadoutTerrainRow _terrainRow(TerrainReading terrain) {
  final slope = terrain.slope;
  final aspect = terrain.aspect;
  final cardinal = aspect == null ? null : aspectCardinal(aspect);
  return ReadoutTerrainRow([
    ReadoutReading(
      kind: ReadoutReadingKind.altitude,
      value: terrain.elevation,
      word: 'readout.altitude',
    ),
    if (slope != null)
      ReadoutReading(
        kind: ReadoutReadingKind.slope,
        value: slope,
        word: 'readout.slope',
        color: slopeRampColor(slope),
      ),
    if (aspect != null && cardinal != null)
      ReadoutReading(
        kind: ReadoutReadingKind.aspect,
        value: aspect,
        word: 'readout.aspect',
        cardinal: cardinal,
        cardinalWord: 'readout.aspects.${cardinal.id}',
      ),
  ]);
}

ReadoutZoneRow _zoneRow(ReadoutZone zone) {
  final known = zoneLevelColors[zone.level];
  final start = zone.startAt;
  final end = zone.endAt;
  DateTime instantOf(int seconds) => DateTime.fromMillisecondsSinceEpoch(
    seconds * _millisecondsPerSecond,
    isUtc: true,
  );
  return ReadoutZoneRow(
    name: zone.name.isEmpty ? null : zone.name,
    description: zone.description.isEmpty ? null : zone.description,
    level: zone.level,
    levelWord: known == null ? null : 'readout.zoneLevels.${zone.level}',
    color: known ?? zoneLevelColors[zoneLevelFallback] ?? '',
    window: start == null && end == null
        ? null
        : ReadoutWindow(
            start: start == null ? null : instantOf(start),
            end: end == null ? null : instantOf(end),
            word: start != null && end != null
                ? 'readout.zoneWindowRange'
                : start != null
                ? 'readout.zoneWindowFrom'
                : 'readout.zoneWindowUntil',
          ),
  );
}
