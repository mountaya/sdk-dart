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

/// The answer a write sent with an `Idempotency-Key` was given the first time,
/// at `extensions.metadata` of the `409` coded `IDEMPOTENCY_ANSWER_UNAVAILABLE`
/// that a repeat of the key gets when that answer cannot be replayed. That
/// happens for one of three reasons: the answer was too large to keep whole,
/// the request failed with a `5xx` after its write was made, or the answer
/// carried a credential shown only once, which is never kept. Whichever it is,
/// the write was made: this says how it was answered and where the resource it
/// made or changed is, so a client reads it again rather than sending the write
/// once more, and revokes a credential it cannot be shown again rather than
/// creating a second one beside it.
final class ResponseMetadataIdempotentAnswer {
  /// Creates a `ResponseMetadataIdempotentAnswer` from the properties it is
  /// given.
  const ResponseMetadataIdempotentAnswer({
    required this.status,
    this.location,
    this.etag,
  });

  /// The HTTP status the first request was answered with: a `2xx` whose answer
  /// carried a credential shown only once, an answer below `500` other than a
  /// `429` that was too large to keep whole, or the `5xx` a request was
  /// answered with after its write was made, such as a `504` when its time
  /// budget ran out once the write had been made.
  final core.int status;

  /// The path of what the write created, relative to this host: the `Location`
  /// its `201` carried, or, for a create whose operation says so, the path of
  /// what it made when the request failed with a `5xx` once that was made.
  /// Absent on every other answer, which names nothing the write created.
  final core.String? location;

  /// The `ETag` that answer carried, the version of the resource it returned,
  /// to send as `If-Match` on the next write once the resource is read again.
  /// Absent where the answer carried none, as a `5xx` never does.
  final core.String? etag;

  /// Reads a `ResponseMetadataIdempotentAnswer` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static ResponseMetadataIdempotentAnswer fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataIdempotentAnswer(
      status: wire.field(map, 'status', wire.integer),
      location: wire.fieldOrNull(map, 'location', wire.string),
      etag: wire.fieldOrNull(map, 'etag', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'status': status,
    'location': ?location,
    'etag': ?etag,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataIdempotentAnswer &&
          other.status == status &&
          other.location == location &&
          other.etag == etag);

  @core.override
  core.int get hashCode => core.Object.hashAll([status, location, etag]);
}
