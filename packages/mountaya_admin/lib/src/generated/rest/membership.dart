// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/organization_role.dart';
import 'package:mountaya_client/src/generated/rest/studio_entitlement.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'capability.dart';

/// A person's membership of one organization they have joined. It pairs the
/// person and the organization, so it has no identifier of its own and names
/// both: `user_id` and `organization_id`. It carries the organization's
/// identity with the role, so a client can name the organization and read the
/// person's role in it without a second read.
///
/// It is not a trimmed `Organization`: this one is about a PERSON's
/// relationship to an organization. It carries the products the organization
/// holds, so a client can tell whether the organization holds Map Studio
/// without reading the organization itself, and what that person may use of Map
/// Studio there, in `studio_entitlements`, which Mountaya resolves from the
/// organization's agreement and the member's role, so a studio shows what the
/// agreement covers without deciding it itself. An invitation waiting for an
/// answer is not a membership: it is a `UserInvitation`.
final class Membership {
  /// Creates a `Membership` from the properties it is given.
  const Membership({
    required this.user_id,
    required this.organization_id,
    required this.organization_name,
    required this.organization_capabilities,
    required this.studio_entitlements,
    required this.role,
    required this.joined_at,
  });

  /// Identifier of the person, the user the session token names.
  final core.String user_id;

  /// Identifier of the organization. It is what every organization-scoped
  /// operation takes as its `organization_id` path parameter.
  final core.String organization_id;

  /// The organization's display name, as it appears to its members.
  final core.String organization_name;

  /// The products the organization holds, as `Capability` members, each at most
  /// once and sorted alphabetically. Empty when it holds none, as a new
  /// organization does. It is what the organization holds, never what this
  /// member may do with it: the role and `studio_entitlements` say that.
  final core.List<Capability> organization_capabilities;

  /// What this person may use of Map Studio in this organization, as
  /// `StudioEntitlement` members, each at most once and sorted alphabetically.
  /// Mountaya resolves it from what the organization holds and from the role,
  /// as `StudioEntitlement` describes: `embed`, `publish`, `video-export` and
  /// `video-organization-modes` only where the organization holds Map
  /// Publishing, and `white-label` only where it holds White label. A change of
  /// agreement or of role reaches it on the next read. Read with a publishable
  /// key, it is narrowed by the organization's safety rules, as what the key is
  /// served is: `profile-insights` only when `with_profile_analysis` is set,
  /// `map-pois` only when `with_overlays` admits the points of interest, and
  /// `map-overlays` only when it admits another overlay. It authorizes nothing
  /// by itself, since every request is still refused by its own rule.
  final core.List<StudioEntitlement> studio_entitlements;

  /// What this person may do in this organization.
  final OrganizationRole role;

  /// When the person joined: when the invitation was accepted, or when the
  /// organization was created for its owner.
  final core.DateTime joined_at;

  /// Reads a `Membership` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Membership fromJson(core.Object? json) {
    final map = wire.object(json);
    return Membership(
      user_id: wire.field(map, 'user_id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      organization_name: wire.field(map, 'organization_name', wire.string),
      organization_capabilities: wire.field(
        map,
        'organization_capabilities',
        wire.listOf(Capability.fromJson),
      ),
      studio_entitlements: wire.field(
        map,
        'studio_entitlements',
        wire.listOf(StudioEntitlement.fromJson),
      ),
      role: wire.field(map, 'role', OrganizationRole.fromJson),
      joined_at: wire.field(map, 'joined_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'user_id': user_id,
    'organization_id': organization_id,
    'organization_name': organization_name,
    'organization_capabilities': organization_capabilities,
    'studio_entitlements': studio_entitlements,
    'role': role,
    'joined_at': wire.writeDateTime(joined_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Membership &&
          other.user_id == user_id &&
          other.organization_id == organization_id &&
          other.organization_name == organization_name &&
          wire.same(
            other.organization_capabilities,
            organization_capabilities,
          ) &&
          wire.same(other.studio_entitlements, studio_entitlements) &&
          other.role == role &&
          other.joined_at == joined_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    user_id,
    organization_id,
    organization_name,
    wire.hashOf(organization_capabilities),
    wire.hashOf(studio_entitlements),
    role,
    joined_at,
  ]);
}
