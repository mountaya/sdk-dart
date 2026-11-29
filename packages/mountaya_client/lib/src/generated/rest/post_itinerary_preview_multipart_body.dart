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
import 'dart:typed_data' as typed_data;

import '../../transport/contracts/operation_caller.dart' as transport;
import '../wire.dart' as wire;
import 'import_granularity.dart';
import 'import_provider.dart';

/// The `multipart/form-data` body the contract writes inline, one part to a
/// property.
final class PostItineraryPreviewMultipartBody {
  /// Creates the form from the parts it is given.
  const PostItineraryPreviewMultipartBody({
    required this.provider,
    required this.file,
    required this.activity_id,
    this.organization_id,
    this.granularity,
  });

  /// Format the upload is parsed in.
  final ImportProvider provider;

  /// The uploaded itinerary file, at most 25 MiB. A larger upload is refused
  /// with `413`, and a file that cannot be read in the named provider's format,
  /// or holds no track, is a `400` naming `file`.
  final typed_data.Uint8List file;

  /// Identifier of the activity to use for the import, one `getActivities`
  /// lists. Required: no file format carries an activity the server reads, so
  /// there is no choice of the source's to fall back on, and a missing part is
  /// a `400` naming `activity_id`.
  final core.String activity_id;

  /// Identifier of the organization the preview is scoped to: the organization
  /// a confirm will create the itinerary in, so the routing is recorded under
  /// it. It must be the key's organization; omitted, it is that organization.
  final core.String? organization_id;

  /// Segmentation granularity. Optional: omit the part for `auto`, semantic
  /// splits on.
  final ImportGranularity? granularity;

  /// The form as the request carries it: one part to a property, in the
  /// contract's order, and none for a property left `null`.
  transport.MultipartBody toMultipart() => transport.MultipartBody(
    fields: {
      'provider': provider,
      'activity_id': activity_id,
      'organization_id': ?organization_id,
      'granularity': ?granularity,
    },
    files: {
      'file': transport.MultipartFile(
        bytes: file,
        contentType: 'application/octet-stream',
      ),
    },
  );

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PostItineraryPreviewMultipartBody &&
          other.provider == provider &&
          wire.same(other.file, file) &&
          other.activity_id == activity_id &&
          other.organization_id == organization_id &&
          other.granularity == granularity);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    provider,
    wire.hashOf(file),
    activity_id,
    organization_id,
    granularity,
  ]);
}
