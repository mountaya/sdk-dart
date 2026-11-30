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

/// Format of the file an itinerary is imported from, uploaded through
/// `multipart/form-data`. Every member names a file format: an itinerary is
/// imported from a file the caller sends, never fetched from another service.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ImportProvider(core.String value) implements core.String {
  /// GPS Exchange Format (.gpx) file upload.
  static const ImportProvider gpx = ImportProvider('gpx');

  /// GeoJSON (.geojson) file upload.
  static const ImportProvider geojson = ImportProvider('geojson');

  /// Keyhole Markup Language (.kml) file upload.
  static const ImportProvider kml = ImportProvider('kml');

  /// Compressed Keyhole Markup Language (.kmz) file upload.
  static const ImportProvider kmz = ImportProvider('kmz');

  /// Flexible and Interoperable Data Transfer (.fit) file upload, course or
  /// activity.
  static const ImportProvider fit = ImportProvider('fit');

  /// Training Center XML (.tcx) file upload, course or activity.
  static const ImportProvider tcx = ImportProvider('tcx');

  /// Reads an `ImportProvider` from its wire value, which may be one this build
  /// has never seen.
  static ImportProvider fromJson(core.Object? json) =>
      ImportProvider(wire.string(json));
}
