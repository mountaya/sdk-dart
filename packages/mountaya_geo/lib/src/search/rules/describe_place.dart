import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../format/rules/round_half_away_from_zero.dart';
import '../../units/contracts/length_unit.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_length.dart';
import '../../units/rules/format_elevation.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';
import '../contracts/search_label.dart';
import '../contracts/search_label_kind.dart';
import '../contracts/search_wording.dart';
import 'place_title.dart';
import 'title_case.dart';

/// The least elevation a point of interest's second line states
/// (`geo.search.describe`).
///
/// An OpenStreetMap `ele` tag missing or malformed reads as 0, and one near sea
/// level tells nothing apart, so below it the distance from the search's origin
/// takes the place.
const double elevationMinMeters = 100;

/// The first figure a distance is not stated at in its small unit: 1,000 m
/// reads `1.0 km`.
const double _distanceFigureCeiling = 1000;

/// The meters in a kilometer.
const double _metersPerKilometer = 1000;

/// The grade of the scale every third path carries, which tells no path apart.
const String _unremarkableGrade = 'hiking';

/// A geocoded place's second line under its title (`geo.search.describe`):
/// what it is, its category worded for the reader, then its region, then its
/// country with its flag, each left out where it repeats the title without
/// regard to case, joined by a middle dot between spaces.
///
/// An address whose geocoder's label is another than its title reads as that
/// label and its country, and a country as what it is alone. [wording] words a
/// category for the reader, and with none a category reads as its English
/// title.
String describePlace(
  data_schema.Place place, {
  SearchWording wording = const SearchWording(),
}) {
  final name = placeTitle(place, wording);
  final primary = placeCategoryWord(place, wording);
  final country = countryToken(place.country, place.countryName);
  final label = place.label ?? '';
  switch (place.category) {
    case data_schema.PlaceCategory.address:
      if (label.isNotEmpty && label.toLowerCase() != name.toLowerCase()) {
        return country.isEmpty ? label : joinTokens([label, country]);
      }
      return joinTokens([suppressIfMatchesName(primary, name), country]);
    case data_schema.PlaceCategory.country:
      return primary;
    default:
      return joinTokens([
        suppressIfMatchesName(primary, name),
        suppressIfMatchesName(place.region, name),
        country,
      ]);
  }
}

/// A point of interest's second line under its title (`geo.search.describe`):
/// its category worded for the reader, then its elevation where it is at least
/// [elevationMinMeters] and otherwise its distance from the search's origin,
/// then its town, else its region, and its country with its flag, each left
/// out where it repeats the title.
///
/// Elevation leads, because three huts a kilometre apart are told apart by
/// their altitude. A figure is stated in [wording]'s units, rounded half away
/// from zero, and in metric with Latin digits where it states none: 1150 m
/// away reads `1.2 km`.
String describePoi(
  data_schema.POI poi, {
  SearchWording wording = const SearchWording(),
}) {
  final name = poiTitle(poi, wording);
  final elevation = poi.elevation;
  final distance = poi.distanceMeters;
  final figure = elevation != null && elevation >= elevationMinMeters
      ? _elevationToken(elevation, wording.units)
      : distance != null && distance > 0
      ? _distanceToken(distance, wording.units)
      : '';
  return joinTokens([
    suppressIfMatchesName(poiCategoryWord(poi, wording), name),
    figure,
    suppressIfMatchesName(poi.city ?? poi.region ?? '', name),
    countryToken(poi.country, poi.countryName),
  ]);
}

/// A way's second line under its title (`geo.search.describe`): its `highway`
/// tag worded for the reader, then its grade on the SAC scale where it is not
/// the unremarkable `hiking`, else its surface, worded as the whole token,
/// `gravel surface`, then its town, else its region, and its country with its
/// flag, each left out where it repeats the title.
String describeWay(
  data_schema.Way way, {
  SearchWording wording = const SearchWording(),
}) {
  final name = wayTitle(way, wording);
  final grade = way.sacScale;
  final surface = way.surface;
  final String second;
  if (grade != null && grade.isNotEmpty && grade != _unremarkableGrade) {
    second = wordFor(
      SearchLabel(kind: SearchLabelKind.sacScale, value: grade),
      titleCase(grade),
      wording,
    );
  } else if (surface != null && surface.isNotEmpty) {
    second = wordFor(
      SearchLabel(kind: SearchLabelKind.surface, value: surface),
      '${titleCase(surface).toLowerCase()} surface',
      wording,
    );
  } else {
    second = '';
  }
  return joinTokens([
    suppressIfMatchesName(highwayWord(way, wording), name),
    second,
    suppressIfMatchesName(way.city ?? way.region ?? '', name),
    countryToken(way.country, way.countryName),
  ]);
}

/// An elevation as a second line states it: whole meters, `3835 m`, or the
/// reader's units.
String _elevationToken(double meters, UnitPreferences? units) => units == null
    ? '${roundHalfAwayFromZero(meters, 0).round()} m'
    : formatElevation(meters, units);

/// A distance as a second line states it: rounded to the nearest ten of its
/// small unit, since a search hit is not placed to the meter, and in the large
/// unit to one decimal once that figure reaches 1,000, so 995 m reads `1.0 km`
/// and never `1000 m`.
///
/// The unit is chosen on the rounded figure. A distance that rounds to zero is
/// nothing: `0 m` claims a hit the reader stands on. With no units, meters and
/// kilometers in Latin digits; with them, the reader's system, language and
/// digits. Every figure rounds half away from zero on its decimal value.
String _distanceToken(double meters, UnitPreferences? units) {
  final imperial = units != null && isImperial(units.length);
  final small = imperial ? LengthUnit.foot : LengthUnit.meter;
  final tens =
      roundHalfAwayFromZero(
        convertLength(meters, LengthUnit.meter, small) / 10,
        0,
      ) *
      10;
  if (tens == 0) return '';
  if (units == null) {
    if (tens < _distanceFigureCeiling) return '${tens.round()} m';
    final tenths = (roundHalfAwayFromZero(meters / _metersPerKilometer, 1) * 10)
        .round();
    return '${tenths ~/ 10}.${tenths % 10} km';
  }
  final patterns = unitPatterns(units.language);
  if (tens < _distanceFigureCeiling) {
    return formatMeasurement(
      tens,
      0,
      imperial ? patterns.foot : patterns.meter,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(
    convertLength(
      meters,
      LengthUnit.meter,
      imperial ? LengthUnit.mile : LengthUnit.kilometer,
    ),
    1,
    imperial ? patterns.mile : patterns.kilometer,
    units.language,
    patterns: patterns,
    minimumFractionDigits: 1,
  );
}
