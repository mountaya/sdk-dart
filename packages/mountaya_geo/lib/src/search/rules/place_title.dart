import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_label.dart';
import '../contracts/search_label_kind.dart';
import '../contracts/search_wording.dart';
import 'title_case.dart';

/// A geocoded place's category as the reader reads it, or nothing where it
/// states none.
String placeCategoryWord(data_schema.Place place, SearchWording wording) {
  final category = place.category;
  if (category == null) return '';
  return wordFor(
    SearchLabel(kind: SearchLabelKind.placeCategory, value: category),
    titleCase(category.toLowerCase()),
    wording,
  );
}

/// A point of interest's category as the reader reads it, or nothing where it
/// states none.
String poiCategoryWord(data_schema.POI poi, SearchWording wording) {
  final category = poi.category;
  if (category == null) return '';
  return wordFor(
    SearchLabel(kind: SearchLabelKind.poiCategory, value: category),
    titleCase(category.toLowerCase()),
    wording,
  );
}

/// A way's `highway` tag as the reader reads it, or nothing where it states
/// none.
String highwayWord(data_schema.Way way, SearchWording wording) {
  final highway = way.highway;
  if (highway == null) return '';
  return wordFor(
    SearchLabel(kind: SearchLabelKind.highway, value: highway),
    titleCase(highway),
    wording,
  );
}

/// A geocoded place's title: its name, else the geocoder's address label for
/// an address with no name, else its category, so no row is titled with
/// nothing.
String placeTitle(data_schema.Place place, SearchWording wording) {
  final name = place.name ?? '';
  if (name.isNotEmpty) return name;
  final label = place.label ?? '';
  if (place.category == data_schema.PlaceCategory.address && label.isNotEmpty) {
    return label;
  }
  return placeCategoryWord(place, wording);
}

/// A point of interest's title: its name, else its category, since many carry
/// no name.
String poiTitle(data_schema.POI poi, SearchWording wording) {
  final name = poi.name ?? '';
  return name.isNotEmpty ? name : poiCategoryWord(poi, wording);
}

/// A way's title: its name, else its `highway` tag, since trails are often
/// unnamed.
String wayTitle(data_schema.Way way, SearchWording wording) {
  final name = way.name ?? '';
  return name.isNotEmpty ? name : highwayWord(way, wording);
}
