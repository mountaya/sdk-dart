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
import 'organization_settings.dart';

/// An organization: the workspace itineraries, zones and collections belong to,
/// together with the settings that shape its embeds. What the organization's
/// agreement entitles it to is not part of it: the products a person's
/// organizations hold are read as `organization_capabilities` on
/// `getMyOrganizations`, and the one entitlement an embed paints by is
/// `white_label`, which every read carries.
final class Organization {
  /// Creates an `Organization` from the properties it is given.
  const Organization({
    required this.created_at,
    required this.etag,
    required this.id,
    required this.name,
    required this.awaiting_agreement,
    required this.settings,
    required this.updated_at,
    required this.white_label,
  });

  /// Timestamp of the organization's creation.
  final core.DateTime created_at;

  /// The version of the organization's own fields, the one the `ETag` of a read
  /// of it carries, opaque and compared whole. Send it as `If-Match` to make
  /// `patchOrganization` conditional. A change to the settings moves the
  /// settings' own `etag` and not this one, so a rename and a settings edit
  /// made at the same moment never refuse each other.
  final core.String etag;

  /// Identifier of the organization, and the value every `{organization_id}`
  /// path takes.
  final core.String id;

  /// Display name of the organization.
  final core.String name;

  /// Whether the organization was created to be covered by an agreement with
  /// Mountaya, which `agreement_requested` on `postOrganization` asks for, and
  /// no agreement has been set for it. It reads false again once one is. It
  /// never grants anything: an organization awaiting its agreement holds no
  /// product, and it is the agreement, once set, that grants the products it
  /// names. It tells a client to wait for the agreement rather than to ask for
  /// a card.
  final core.bool awaiting_agreement;

  /// The settings that shape the organization's embeds. They are changed
  /// through `patchOrganizationSettings` rather than through an organization
  /// update.
  final OrganizationSettings settings;

  /// Timestamp of the organization's last change. Always present: it equals
  /// `created_at` until the organization is first changed.
  final core.DateTime updated_at;

  /// Whether the organization may suppress the Mountaya mark on its embedded
  /// maps and exported video, which its agreement decides. It is the one
  /// entitlement this contract returns on the organization, so an embed decides
  /// whether to paint the mark from the read it already makes. When it cannot
  /// be read at that moment it reads `false`, which paints the mark.
  ///
  /// It never suppresses tile attribution. MapTiler, OpenStreetMap and
  /// meteoblue credits are a licence obligation and stay on every map, whatever
  /// the organization holds.
  final core.bool white_label;

  /// Reads an `Organization` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static Organization fromJson(core.Object? json) {
    final map = wire.object(json);
    return Organization(
      created_at: wire.field(map, 'created_at', wire.dateTime),
      etag: wire.field(map, 'etag', wire.string),
      id: wire.field(map, 'id', wire.string),
      name: wire.field(map, 'name', wire.string),
      awaiting_agreement: wire.field(map, 'awaiting_agreement', wire.boolean),
      settings: wire.field(map, 'settings', OrganizationSettings.fromJson),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
      white_label: wire.field(map, 'white_label', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'created_at': wire.writeDateTime(created_at),
    'etag': etag,
    'id': id,
    'name': name,
    'awaiting_agreement': awaiting_agreement,
    'settings': settings.toJson(),
    'updated_at': wire.writeDateTime(updated_at),
    'white_label': white_label,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Organization &&
          other.created_at == created_at &&
          other.etag == etag &&
          other.id == id &&
          other.name == name &&
          other.awaiting_agreement == awaiting_agreement &&
          other.settings == settings &&
          other.updated_at == updated_at &&
          other.white_label == white_label);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    created_at,
    etag,
    id,
    name,
    awaiting_agreement,
    settings,
    updated_at,
    white_label,
  ]);
}
