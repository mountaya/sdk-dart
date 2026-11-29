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

import '../wire.dart' as wire;
import 'export_format.dart';
import 'export_variant.dart';

/// Which itinerary to prepare a download for, and in what file format.
///
/// The itinerary must be one you can already read; nothing here widens access.
/// Only `format` and `variant` shape the file, so the same itinerary can be
/// prepared repeatedly in different formats without side effects. `variant`
/// applies to the two time-series formats only; supplying it with any other
/// format is refused.
final class ExportItineraryInput {
  /// Creates an `ExportItineraryInput` from the properties it is given.
  const ExportItineraryInput({
    required this.id,
    required this.format,
    this.variant,
  });

  /// Identifier of the itinerary to export, a UUID in its canonical form of 36
  /// characters with four hyphens. Any other value, the nil UUID included, is
  /// refused with VALIDATION_FAILED at ["input", "id"]. Example:
  /// "0b6d1a4e-6d3f-4f7a-9c2e-1f0a5b8c3d21".
  final core.String id;

  /// File format to export.
  final ExportFormat format;

  /// File type of a time-series export. Applies to FIT and TCX only: supplying
  /// it with any other format is VALIDATION_FAILED at ["input", "variant"]
  /// rather than ignored. Defaults to COURSE when omitted with FIT or TCX.
  final ExportVariant? variant;

  /// Reads an `ExportItineraryInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ExportItineraryInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return ExportItineraryInput(
      id: wire.field(map, 'id', wire.string),
      format: wire.field(map, 'format', ExportFormat.fromJson),
      variant: wire.fieldOrNull(map, 'variant', ExportVariant.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'format': format,
    'variant': ?variant,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ExportItineraryInput &&
          other.id == id &&
          other.format == format &&
          other.variant == variant);

  @core.override
  core.int get hashCode => core.Object.hashAll([id, format, variant]);
}
