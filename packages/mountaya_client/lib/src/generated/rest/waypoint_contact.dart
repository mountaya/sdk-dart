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

/// How to reach the place a waypoint marks: a hut to book, a shop to call, an
/// aid station to find. Deliberately a flat, single-line shape rather than a
/// structured postal address: an itinerary waypoint is a place on a map, not a
/// billing party. Null when the waypoint carries no contact details.
final class WaypointContact {
  /// Creates a `WaypointContact` from the properties it is given.
  ///
  /// `address`, `booking_url`, `email`, `opening_hours`, `phone` and `website`
  /// are setters, assigned in a cascade after the type is built.
  WaypointContact();

  /// Postal address on a single line, as it would be written on an envelope or
  /// typed into a navigation app. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get address => _address?.value;

  /// Assigns `address`, `null` included, which is then sent.
  set address(core.String? value) =>
      _address = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _address;

  /// Absolute `http` or `https` URL where a stay, table or slot at this place
  /// can be booked. Any other scheme is rejected: a renderer turns this into a
  /// link a reader clicks, so `javascript:` and `data:` are refused at the API
  /// rather than left for each client to remember. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  rfc3986.Url? get booking_url => _booking_url?.value;

  /// Assigns `booking_url`, `null` included, which is then sent.
  set booking_url(rfc3986.Url? value) =>
      _booking_url = wire.Assigned<rfc3986.Url?>(value);

  wire.Assigned<rfc3986.Url?>? _booking_url;

  /// Contact email address for this place, parsed as an RFC 5322 address; a
  /// value that does not parse as one is a 400. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get email => _email?.value;

  /// Assigns `email`, `null` included, which is then sent.
  set email(core.String? value) => _email = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _email;

  /// Opening hours in free text, as published by the place itself: seasons,
  /// days and hours vary too much between huts, shops and aid stations to be
  /// worth structuring. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get opening_hours => _opening_hours?.value;

  /// Assigns `opening_hours`, `null` included, which is then sent.
  set opening_hours(core.String? value) =>
      _opening_hours = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _opening_hours;

  /// Contact phone number, in international format where known. Digits, spaces
  /// and the punctuation a printed number uses (`+ - . ( ) /`), starting with a
  /// digit, a `+` or a `(` and carrying at least three digits. Free text is
  /// refused: a renderer turns this into a `tel:` link, and a number that
  /// cannot be dialled is worse than no number at all. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get phone => _phone?.value;

  /// Assigns `phone`, `null` included, which is then sent.
  set phone(core.String? value) => _phone = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _phone;

  /// Absolute `http` or `https` URL of this place's website. Any other scheme
  /// is rejected, for the reason `booking_url` states. Null when not provided.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  rfc3986.Url? get website => _website?.value;

  /// Assigns `website`, `null` included, which is then sent.
  set website(rfc3986.Url? value) =>
      _website = wire.Assigned<rfc3986.Url?>(value);

  wire.Assigned<rfc3986.Url?>? _website;

  /// Reads a `WaypointContact` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointContact fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointContact();
    if (map.containsKey('address')) {
      result.address = wire.fieldOrNull(map, 'address', wire.string);
    }
    if (map.containsKey('booking_url')) {
      result.booking_url = wire.fieldOrNull(map, 'booking_url', wire.url);
    }
    if (map.containsKey('email')) {
      result.email = wire.fieldOrNull(map, 'email', wire.string);
    }
    if (map.containsKey('opening_hours')) {
      result.opening_hours = wire.fieldOrNull(
        map,
        'opening_hours',
        wire.string,
      );
    }
    if (map.containsKey('phone')) {
      result.phone = wire.fieldOrNull(map, 'phone', wire.string);
    }
    if (map.containsKey('website')) {
      result.website = wire.fieldOrNull(map, 'website', wire.url);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_address case final assigned?) 'address': assigned.value,
    if (_booking_url case final assigned?)
      'booking_url': wire.orNull(assigned.value, wire.writeUrl),
    if (_email case final assigned?) 'email': assigned.value,
    if (_opening_hours case final assigned?) 'opening_hours': assigned.value,
    if (_phone case final assigned?) 'phone': assigned.value,
    if (_website case final assigned?)
      'website': wire.orNull(assigned.value, wire.writeUrl),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointContact &&
          other._address == _address &&
          other._booking_url == _booking_url &&
          other._email == _email &&
          other._opening_hours == _opening_hours &&
          other._phone == _phone &&
          other._website == _website);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    _address,
    _booking_url,
    _email,
    _opening_hours,
    _phone,
    _website,
  ]);
}
