// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// File format for route or itinerary export. `fit` and `tcx` additionally
/// accept an ExportVariant selecting the course or activity file type;
/// supplying one for any other format is rejected.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ExportFormat(core.String value) implements core.String {
  /// GPS Exchange Format (.gpx), compatible with most GPS devices and apps.
  static const ExportFormat gpx = ExportFormat('gpx');

  /// GeoJSON FeatureCollection (.geojson), a standard format for geographic
  /// data.
  static const ExportFormat geojson = ExportFormat('geojson');

  /// Keyhole Markup Language (.kml), the Google Earth and Maps interchange
  /// format.
  static const ExportFormat kml = ExportFormat('kml');

  /// Compressed Keyhole Markup Language (.kmz), a zipped KML document.
  static const ExportFormat kmz = ExportFormat('kmz');

  /// Flexible and Interoperable Data Transfer (.fit), the native Garmin, Wahoo
  /// and Coros format. Accepts an ExportVariant.
  static const ExportFormat fit = ExportFormat('fit');

  /// Training Center XML (.tcx), accepted by Garmin Connect, Strava and
  /// TrainingPeaks. Accepts an ExportVariant. A course's name is cut to the 15
  /// characters the format allows, and a course point's to 10.
  static const ExportFormat tcx = ExportFormat('tcx');

  /// Comma-separated values (.csv), a flat coordinate table for spreadsheets
  /// and analysis. Lossy: segments, styling and metadata are not preserved, so
  /// a CSV export cannot be imported back. A name beginning with =, +, -, @, a
  /// tab or a carriage return, or with the full-width =, +, - or @, is prefixed
  /// with a single quote (') so a spreadsheet reads it as text.
  static const ExportFormat csv = ExportFormat('csv');

  /// Reads an `ExportFormat` from its wire value, which may be one this build
  /// has never seen.
  static ExportFormat fromJson(core.Object? json) =>
      ExportFormat(wire.string(json));
}
