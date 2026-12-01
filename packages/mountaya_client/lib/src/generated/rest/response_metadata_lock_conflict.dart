// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'conflict_metadata.dart';

/// Response metadata returned when a write is refused because a soft lock is
/// held on the entity it would change. Carries the identifier of the member
/// holding that lock. On a collaboration signal it is the all-zero UUID when
/// the entity is unlocked and the user the session token names lacks the lock a
/// draft requires; the other writes carry this metadata only when a member
/// holds the lock.
///
/// Every write that participates in an editing session answers with this shape:
/// the segment, segment-group and waypoint mutations, the itinerary
/// publication, the zone update, the zone publication, and the collaboration
/// signals themselves. A client therefore has one branch for "somebody is
/// editing this" rather than one per endpoint. The two publications, of an
/// itinerary and of a zone, are the writes a lock of the caller's own also
/// refuses: publishing needs every lock on the resource released, so there the
/// holder can be the caller.
final class ResponseMetadataLockConflict {
  /// Creates a `ResponseMetadataLockConflict` from the properties it is given.
  const ResponseMetadataLockConflict({required this.holder});

  /// The member holding the lock, so a client can name who is editing rather
  /// than only report that somebody is; on a publication, possibly the caller.
  /// On a collaboration signal, the all-zero UUID when the entity is unlocked
  /// and the user the session token names lacks the lock a draft requires.
  final ConflictMetadata holder;

  /// Reads a `ResponseMetadataLockConflict` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ResponseMetadataLockConflict fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataLockConflict(
      holder: wire.field(map, 'holder', ConflictMetadata.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'holder': holder.toJson()};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataLockConflict && other.holder == holder);

  @core.override
  core.int get hashCode => core.Object.hashAll([holder]);
}
