import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../style/rules/ascii_lowercase.dart';

/// The Data API category each category of the points of interest's tiles
/// reads as, keyed by the tile's category as OpenMapTiles spells it, in small
/// letters (`geo.layers.poi-category`).
///
/// Several tile categories read as one: a spring, a drinking water tap and a
/// well are each a water source, since the API's category says what a place
/// is for.
const Map<String, data_schema.POICategory> poiTileCategories = {
  'alpine_hut': data_schema.POICategory.hut,
  'cafe': data_schema.POICategory.cafe,
  'camp_site': data_schema.POICategory.campsite,
  'caravan_site': data_schema.POICategory.caravanSite,
  'chalet': data_schema.POICategory.accommodation,
  'drinking_water': data_schema.POICategory.waterSource,
  'fast_food': data_schema.POICategory.restaurant,
  'food_court': data_schema.POICategory.restaurant,
  'guest_house': data_schema.POICategory.accommodation,
  'hospital': data_schema.POICategory.hospital,
  'hostel': data_schema.POICategory.accommodation,
  'hotel': data_schema.POICategory.accommodation,
  'parking': data_schema.POICategory.parking,
  'pharmacy': data_schema.POICategory.pharmacy,
  'restaurant': data_schema.POICategory.restaurant,
  'shelter': data_schema.POICategory.shelter,
  'spring': data_schema.POICategory.waterSource,
  'toilets': data_schema.POICategory.toilets,
  'viewpoint': data_schema.POICategory.viewpoint,
  'water_well': data_schema.POICategory.waterSource,
  'wilderness_hut': data_schema.POICategory.hut,
};

/// The Data API category a point of interest of the tiles is, read from the
/// [category] its feature carries (`geo.layers.poi-category`): its entry in
/// [poiTileCategories], or `null` where the table names none, so a click on
/// the map never asks the API about a category the reader did not point at.
///
/// The category is read with its ASCII capitals folded and nothing else,
/// never by a locale's case rules, and matched exactly, nothing trimmed:
/// `Restaurant` and `DRINKING_WATER` read as the table's, while ` cafe`, a
/// full-width `ＣＡＦＥ`, the empty category and `constructor`, which another
/// language's objects all inherit, read as none.
data_schema.POICategory? poiCategoryOf(String category) =>
    poiTileCategories[asciiLowercase(category)];
