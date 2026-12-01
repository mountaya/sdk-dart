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

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `itinerary.segment_group.deleted`: A segment group was dissolved.
///
/// A segment group was deleted, or dissolved because a change left it fewer
/// than two segments. Its segments are kept.
///
/// `data.object` is an `ItinerarySegmentGroupEventObject`.
///
/// Recorded by:
/// - `itinerary.segment.insert`, triggered by `postItinerarySegment`. For each
///   group of the itinerary the change leaves fewer than two segments, which
///   dissolves it. The change takes no segment out of a group, so this is only
///   ever a group that already held fewer than two.
/// - `itinerary.segment.update`, triggered by `patchItinerarySegment`. For each
///   group of the itinerary the change leaves fewer than two segments, which
///   dissolves it. The change takes no segment out of a group, so this is only
///   ever a group that already held fewer than two.
/// - `itinerary.segment.delete`, triggered by `deleteItinerarySegment`. When
///   the segment's group is left fewer than two segments, which dissolves it.
/// - `itinerary.segment.merge`, triggered by `postItinerarySegmentMerge`. When
///   the merge leaves a group fewer than two segments, which dissolves it.
/// - `itinerary.segment.split`, triggered by `postItinerarySegmentSplit`. For
///   each group of the itinerary the change leaves fewer than two segments,
///   which dissolves it. The change takes no segment out of a group, so this is
///   only ever a group that already held fewer than two.
/// - `itinerary.segment.convert`, triggered by `postItinerarySegmentConvert`.
///   For each group of the itinerary the change leaves fewer than two segments,
///   which dissolves it. The change takes no segment out of a group, so this is
///   only ever a group that already held fewer than two.
/// - `itinerary.segment_group.create`, triggered by
///   `postItinerarySegmentGroup`. For each group of the itinerary the change
///   leaves fewer than two segments, which dissolves it. The change takes no
///   segment out of a group, so this is only ever a group that already held
///   fewer than two.
/// - `itinerary.segment_group.update`, triggered by
///   `patchItinerarySegmentGroup`. For each group of the itinerary the change
///   leaves fewer than two segments, which dissolves it: the group itself when
///   the change takes segments out of it, and any other group that already held
///   fewer than two.
/// - `itinerary.segment_group.delete`, triggered by
///   `deleteItinerarySegmentGroup`. Always. Its segments are kept, ungrouped,
///   and record no event of their own.
final class ItinerarySegmentGroupDeletedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentGroupDeletedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItinerarySegmentGroupEventObject`.
  final WebhookEventPayloadData<
    admin_schema.ItinerarySegmentGroupEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItinerarySegmentGroupEventObject`.
  static ItinerarySegmentGroupDeletedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentGroupEventObject) {
      return null;
    }
    return ItinerarySegmentGroupDeletedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
