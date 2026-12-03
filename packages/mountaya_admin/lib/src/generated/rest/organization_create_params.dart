// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

/// A new organization. The name and the acceptance of the Terms of Service are
/// required. The website is optional and does one thing: its host seeds the
/// embed domain allowlist, so a new organization's keys work from its own site
/// from the start. Omit it and the allowlist starts empty: no page but
/// Mountaya's own can call the API with the organization's keys from a browser,
/// and no site but Mountaya's own can frame its hosted embed, until it is set:
/// by `patchOrganizationSettings` on a self-serve organization, and by
/// Mountaya, as the agreement states, once an agreement covers it.
/// `agreement_requested` says which way the organization is meant to be
/// covered, by an agreement with Mountaya or by the card it saves for the Data
/// API.
final class OrganizationCreateParams {
  /// Creates an `OrganizationCreateParams` from the properties it is given.
  const OrganizationCreateParams({
    required this.name,
    this.website,
    this.agreement_requested,
    required this.terms_accepted,
  });

  /// Display name of the organization: 2 to 30 characters as sent, and still at
  /// least 2 once leading and trailing whitespace is trimmed, which is the form
  /// it is stored in. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// The organization's website as a full URL, scheme included. Its host seeds
  /// the embed domain allowlist, which is why the scheme is required rather
  /// than merely conventional: a bare host, or a scheme that is not http or
  /// https, would land in the allowlist and silently deny every embed. An empty
  /// string is accepted and seeds nothing. A host longer than the 253
  /// characters a domain name may run to is a `400` at `website`, the limit
  /// every entry of the allowlist is held to.
  ///
  /// Set once, at creation. `patchOrganization` takes the name alone, so there
  /// is no operation in this contract that changes the website afterwards.
  ///
  /// The ceiling is the conventional URL one rather than the 500 a waypoint's
  /// link carries. A waypoint link is one of many on a place a person authored;
  /// this is one address per organization.
  final rfc3986.Url? website;

  /// Whether the organization is meant to be covered by an agreement with
  /// Mountaya rather than by a card. True records that choice, which
  /// `awaiting_agreement` on the organization then reports until an agreement
  /// is set, and the organization holds no product until that agreement grants
  /// the ones it names. It grants nothing itself and opens nothing. Omitted or
  /// false, the organization is self-serve: it holds no product until its first
  /// card opens the metered Data API subscription.
  ///
  /// Left out, the server applies the default the contract states.
  final core.bool? agreement_requested;

  /// Whether the user the session token names accepts Mountaya's [Terms of
  /// Service](https://www.mountaya.com/en/legal/terms-of-service/) on behalf of
  /// the new organization, and confirms that it acts for business purposes. It
  /// must be `true`: `false` is a `400` at `terms_accepted`, and nothing is
  /// created. Mountaya keeps a dated record of the acceptance, with the version
  /// of the terms and the user who accepted them, so send `true` only once that
  /// user has accepted.
  final core.bool terms_accepted;

  /// Reads an `OrganizationCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationCreateParams(
      name: wire.field(map, 'name', wire.string),
      website: wire.fieldOrNull(map, 'website', wire.url),
      agreement_requested: wire.fieldOrNull(
        map,
        'agreement_requested',
        wire.boolean,
      ),
      terms_accepted: wire.field(map, 'terms_accepted', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'website': ?wire.orNull(website, wire.writeUrl),
    'agreement_requested': ?agreement_requested,
    'terms_accepted': terms_accepted,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationCreateParams &&
          other.name == name &&
          other.website == website &&
          other.agreement_requested == agreement_requested &&
          other.terms_accepted == terms_accepted);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([name, website, agreement_requested, terms_accepted]);
}
