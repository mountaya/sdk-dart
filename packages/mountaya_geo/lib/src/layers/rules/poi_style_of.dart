import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../style/contracts/hex_color.dart';
import '../contracts/poi_style.dart';

/// How a point of interest of each category the Data API declares is drawn,
/// the table the points of interest's tiles are painted with, so a search
/// result's pin lies on the tile's own in the same glyph and colour
/// (`geo.layers.poi-style`).
///
/// It names every category the contract declares. `POICategory` is open, so a
/// category the vocabulary gains later decodes as itself, and has no entry
/// until this table names it.
const Map<data_schema.POICategory, PoiStyle> poiCategoryStyles = {
  data_schema.POICategory.accommodation: PoiStyle(
    glyph: 'apartment-building',
    color: HexColor(hex: '#7b1fa2'),
  ),
  data_schema.POICategory.airport: PoiStyle(
    glyph: 'airport',
    color: HexColor(hex: '#455a64'),
  ),
  data_schema.POICategory.busStation: PoiStyle(
    glyph: 'bus',
    color: HexColor(hex: '#455a64'),
  ),
  data_schema.POICategory.cableCar: PoiStyle(
    glyph: 'tram',
    color: HexColor(hex: '#455a64'),
  ),
  data_schema.POICategory.cafe: PoiStyle(
    glyph: 'cutlery',
    color: HexColor(hex: '#e53935'),
  ),
  data_schema.POICategory.campsite: PoiStyle(
    glyph: 'camping',
    color: HexColor(hex: '#2e7d32'),
  ),
  data_schema.POICategory.caravanSite: PoiStyle(
    glyph: 'camper-van',
    color: HexColor(hex: '#6d4c41'),
  ),
  data_schema.POICategory.hospital: PoiStyle(
    glyph: 'medical-cross',
    color: HexColor(hex: '#d81b60'),
  ),
  data_schema.POICategory.hut: PoiStyle(
    glyph: 'hut',
    color: HexColor(hex: '#ff9800'),
  ),
  data_schema.POICategory.parking: PoiStyle(
    glyph: 'parking-sign',
    color: HexColor(hex: '#1565c0'),
  ),
  data_schema.POICategory.pass: PoiStyle(
    glyph: 'pass',
    color: HexColor(hex: '#795548'),
  ),
  data_schema.POICategory.peak: PoiStyle(
    glyph: 'mountain',
    color: HexColor(hex: '#5d4037'),
  ),
  data_schema.POICategory.pharmacy: PoiStyle(
    glyph: 'medical-cross',
    color: HexColor(hex: '#4caf50'),
  ),
  data_schema.POICategory.restaurant: PoiStyle(
    glyph: 'cutlery',
    color: HexColor(hex: '#e53935'),
  ),
  data_schema.POICategory.shelter: PoiStyle(
    glyph: 'campground',
    color: HexColor(hex: '#ff9800'),
  ),
  data_schema.POICategory.supermarket: PoiStyle(
    glyph: 'cart',
    color: HexColor(hex: '#8e24aa'),
  ),
  data_schema.POICategory.toilets: PoiStyle(
    glyph: 'toilet',
    color: HexColor(hex: '#0288d1'),
  ),
  data_schema.POICategory.trainStation: PoiStyle(
    glyph: 'train',
    color: HexColor(hex: '#455a64'),
  ),
  data_schema.POICategory.viewpoint: PoiStyle(
    glyph: 'eye',
    color: HexColor(hex: '#00897b'),
  ),
  data_schema.POICategory.waterSource: PoiStyle(
    glyph: 'droplet',
    color: HexColor(hex: '#2196f3'),
  ),
};

/// How a point of interest of [category] is drawn: its entry in
/// [poiCategoryStyles], or `null` for a category the table does not name,
/// whose pin is its caller's to draw.
///
/// The category is matched exactly, letter case included, as the Data API
/// spells it: `HUT` is a hut, and `hut` names no category.
PoiStyle? poiStyleOf(data_schema.POICategory category) =>
    poiCategoryStyles[category];
