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

/// A ceiling a write can meet, as `limit` names it on the
/// `ResponseMetadataLimitReached` of every refusal coded `LIMIT_REACHED`. Each
/// is a count of something the organization or the person holds, never a rate,
/// and each is refused with a `429` that carries no `Retry-After`, since no
/// wait lifts it: something is freed, or the organization's agreement changes.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const LimitKey(core.String value) implements core.String {
  /// The domains an organization may list as allowed in its safety rules at
  /// once, 1 unless the organization's agreement says otherwise, or unlimited.
  /// An entry naming the loopback (`localhost`, a name under `.localhost`,
  /// `127.0.0.0/8` or `[::1]`) is not counted.
  static const LimitKey allowedDomains = LimitKey('allowed-domains');

  /// The invitations an organization may have waiting for an answer at once,
  /// 500, which no agreement changes.
  static const LimitKey pendingInvitations = LimitKey('pending-invitations');

  /// The itineraries a person's personal space keeps, three, which no agreement
  /// and no card changes.
  static const LimitKey personalItineraries = LimitKey('personal-itineraries');

  /// The itineraries an organization may have published at once, as its
  /// agreement sets.
  static const LimitKey publishedItineraries = LimitKey(
    'published-itineraries',
  );

  /// The zones an organization may have published at once, as its agreement
  /// sets.
  static const LimitKey publishedZones = LimitKey('published-zones');

  /// The members an organization may have, counting the invitations waiting for
  /// an answer, as its agreement sets.
  static const LimitKey seats = LimitKey('seats');

  /// The webhook endpoints an organization may hold at once, enabled and
  /// disabled, 2 unless the organization's agreement says otherwise, 6 at most
  /// and never unlimited.
  static const LimitKey webhookEndpoints = LimitKey('webhook-endpoints');

  /// Reads a `LimitKey` from its wire value, which may be one this build has
  /// never seen.
  static LimitKey fromJson(core.Object? json) => LimitKey(wire.string(json));
}
