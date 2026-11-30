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

import 'export_format.dart';
import 'export_variant.dart';
import 'read_surface.dart';

/// The query of `getItineraryExport`, one property to a parameter.
final class GetItineraryExportQuery {
  /// Creates the query from the parameters it is given.
  const GetItineraryExportQuery({
    required this.format,
    this.variant,
    this.segment_id,
    this.surface,
  });

  /// File format to render. Required: there is no default, because a download
  /// whose format the caller did not choose is never the right guess. One of
  /// `gpx`, `geojson`, `kml`, `kmz`, `fit`, `tcx`, or `csv`; the schema below
  /// describes what each one carries. The value also decides the response
  /// `Content-Type` and the extension in `Content-Disposition`, so it is the
  /// single input that determines what the browser saves.
  final ExportFormat format;

  /// File type of a time-series export, applicable to the `fit` and `tcx`
  /// formats only and defaulting to `course` when omitted. Supplying it for any
  /// other format is rejected.
  final ExportVariant? variant;

  /// Narrows the export to one segment of the itinerary. Omit it to export the
  /// whole itinerary. A single-segment export carries that segment's geometry
  /// alone and no waypoints, since a waypoint belongs to the itinerary rather
  /// than to any one segment, and the download is named `<itinerary name> -
  /// <segment name>`. An id that names no segment of this itinerary answers
  /// 404, the same as an unknown itinerary, so the response never confirms that
  /// a segment exists elsewhere.
  ///
  /// The id is matched against the version exported. A published snapshot's
  /// segments carry their own ids, which change at every publish, so a draft
  /// segment's id answers 404 there. So does a segment of this itinerary that
  /// holds no geometry, which a whole-itinerary export leaves out.
  final core.String? segment_id;

  /// Reads the published snapshot rather than the draft. `published` is the
  /// only accepted value: there is deliberately no `draft` spelling, because
  /// the param only ever narrows what the caller is served. An unrecognized
  /// value is rejected with a validation error rather than silently ignored. A
  /// read of one itinerary, or of one zone, refuses it with `403` when it is
  /// personal, owned by no organization, to the person whose it is: the
  /// published surface is what a video and an embed are made of, and a personal
  /// itinerary or zone makes neither. Every other caller reads a personal
  /// itinerary or zone as published, and since one is never published it is
  /// answered as one that does not exist.
  final ReadSurface? surface;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'format': format,
    'variant': ?variant,
    'segment_id': ?segment_id,
    'surface': ?surface,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetItineraryExportQuery &&
          other.format == format &&
          other.variant == variant &&
          other.segment_id == segment_id &&
          other.surface == surface);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([format, variant, segment_id, surface]);
}
