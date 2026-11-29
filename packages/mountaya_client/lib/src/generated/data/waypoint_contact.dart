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

/// How to reach the place a waypoint marks. Deliberately flat and single-line
/// rather than a structured postal address: an itinerary waypoint is a place on
/// a map, not a billing party.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaypointContact {
  /// Creates a `WaypointContact` from the properties it is given.
  const WaypointContact({
    this.website,
    this.phone,
    this.email,
    this.address,
    this.openingHours,
    this.bookingUrl,
  });

  /// Absolute URL of this place's website; null when not provided.
  final rfc3986.Url? website;

  /// Contact phone number, in international format where known; null when not
  /// provided.
  final core.String? phone;

  /// Contact email address; null when not provided.
  final core.String? email;

  /// Postal address on a single line; null when not provided.
  final core.String? address;

  /// Opening hours in free text, as published by the place itself; null when
  /// not provided.
  final core.String? openingHours;

  /// Absolute URL where a stay, table or slot can be booked; null when not
  /// provided.
  final rfc3986.Url? bookingUrl;

  /// Reads a `WaypointContact` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointContact fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointContact(
      website: wire.fieldOrNull(map, 'website', wire.url),
      phone: wire.fieldOrNull(map, 'phone', wire.string),
      email: wire.fieldOrNull(map, 'email', wire.string),
      address: wire.fieldOrNull(map, 'address', wire.string),
      openingHours: wire.fieldOrNull(map, 'openingHours', wire.string),
      bookingUrl: wire.fieldOrNull(map, 'bookingUrl', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'website': ?website,
    'phone': ?phone,
    'email': ?email,
    'address': ?address,
    'openingHours': ?openingHours,
    'bookingUrl': ?bookingUrl,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointContact &&
          other.website == website &&
          other.phone == phone &&
          other.email == email &&
          other.address == address &&
          other.openingHours == openingHours &&
          other.bookingUrl == bookingUrl);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    website,
    phone,
    email,
    address,
    openingHours,
    bookingUrl,
  ]);
}
