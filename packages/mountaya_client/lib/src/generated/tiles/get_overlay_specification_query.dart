// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

/// The query of `getOverlaySpecification`, one property to a parameter.
final class GetOverlaySpecificationQuery {
  /// Creates the query from the parameters it is given.
  const GetOverlaySpecificationQuery({this.organization_id});

  /// The studio scope the map draws in, named by the organization's identifier.
  /// A value that is not a UUID in its canonical form, or the nil UUID, is a
  /// `400` naming `organization_id`.
  ///
  /// Under a publishable key or a share token it may name only the credential's
  /// own organization: any other identifier is a `403`, whether or not it
  /// exists. It changes nothing but being echoed, so a request sending it is
  /// answered as one that omits it, and every URL template an answer returns
  /// under `sources[].tiles` for a layer that takes it carries the same
  /// `organization_id`.
  ///
  /// A request from Mountaya's web application, which carries the person's own
  /// session rather than a key or a share token, uses it to choose the scope it
  /// draws in. Omitted, the scope is the person's own space, which has no
  /// identifier of its own to send. Naming an organization the person is a
  /// member of makes that organization the scope. Any other identifier, an
  /// organization the person is not a member of or one that does not exist, is
  /// a `404`, so the parameter cannot be used to learn which organizations
  /// exist.
  ///
  /// What a scope draws depends on the layer. The overlays served under a key
  /// or a share token are the ones the organization's overlay allowlist admits.
  /// From Mountaya's web application, the person's own space draws the points
  /// of interest alone, and an organization draws every overlay when it holds
  /// Map Studio and the points of interest alone when it does not, an overlay
  /// outside the scope being a `403`. The itinerary and zone tiles draw what
  /// the scope holds: in the person's own space, their own itineraries and
  /// zones, which belong to no organization, and in an organization, its
  /// itineraries and zones, never those of another space the person belongs to.
  final core.String? organization_id;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'organization_id': ?organization_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOverlaySpecificationQuery &&
          other.organization_id == organization_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([organization_id]);
}
