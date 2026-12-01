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

import 'rest/agent_run_event.dart';
import 'rest/collab_stream_event.dart';

/// The union each stream this build prints reads its events as, by the
/// operation that opens it, in the model's order.
const core.Map<core.String, core.Type> streamEventUnions = {
  'getAgentRunEvents': AgentRunEvent,
  'getItineraryEvents': CollabStreamEvent,
  'getOrganizationEvents': CollabStreamEvent,
  'getZoneEvents': CollabStreamEvent,
};

/// The members of each union [streamEventUnions] names, each by the value its
/// discriminator names it with, in the contract's order: every member this
/// build prints, which a stream's reader hands on as an ordinary event unless
/// `sdk/SPEC.md` section 12 names its part.
const core.Map<core.Type, core.Set<core.String>> streamEventMembers = {
  AgentRunEvent: {
    'message-delta',
    'message',
    'tool-call',
    'tool-result',
    'confirm-required',
    'tool-abandoned',
    'checks-unmet',
    'awaiting-input',
    'budget-exhausted',
    'error',
    'done',
    'reconnect',
  },
  CollabStreamEvent: {
    'itinerary.changed',
    'segment.changed',
    'waypoint.changed',
    'zone.changed',
    'collection.changed',
    'presence.snapshot',
    'presence.join',
    'presence.leave',
    'lock.snapshot',
    'lock.acquired',
    'lock.released',
    'selection',
    'cursor',
    'draft.update',
    'draft.clear',
    'reconnect',
  },
};
