// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;
import 'export_format.dart';

/// A prepared itinerary download.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ExportItineraryResult {
  /// Creates an `ExportItineraryResult` from the properties it is given.
  const ExportItineraryResult({
    this.url,
    this.filename,
    this.format,
    this.expiresAt,
  });

  /// Signed download URL. It is valid for ten minutes, may be fetched once or
  /// many times within that window, and requires no further authentication.
  final rfc3986.Url? url;

  /// Suggested file name: the itinerary's name keeping only the letters a to z
  /// and A to Z, the accented letters French uses (such as é, è, à, ç and œ),
  /// digits, spaces, dots, underscores and hyphens, trimmed, or "export" when
  /// nothing is left, followed by the extension for the requested format. A
  /// name written in another script, such as Chinese or Japanese, therefore
  /// comes out as "export". Example: "Tour du Mont-Blanc.gpx".
  final core.String? filename;

  /// Format the download is encoded in, echoed from the request.
  final ExportFormat? format;

  /// When the URL stops working, ten minutes after it was minted, as an RFC
  /// 3339 timestamp. Example: "2026-07-28T12:10:00Z".
  final core.DateTime? expiresAt;

  /// Reads an `ExportItineraryResult` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ExportItineraryResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ExportItineraryResult(
      url: wire.fieldOrNull(map, 'url', wire.url),
      filename: wire.fieldOrNull(map, 'filename', wire.string),
      format: wire.fieldOrNull(map, 'format', ExportFormat.fromJson),
      expiresAt: wire.fieldOrNull(map, 'expiresAt', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'url': ?url,
    'filename': ?filename,
    'format': ?format,
    'expiresAt': ?wire.orNull(expiresAt, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ExportItineraryResult &&
          other.url == url &&
          other.filename == filename &&
          other.format == format &&
          other.expiresAt == expiresAt);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([url, filename, format, expiresAt]);
}
