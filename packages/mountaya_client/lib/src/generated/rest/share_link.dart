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

import '../wire.dart' as wire;

/// The share link of one itinerary or one collection: the token that opens it
/// and when it was minted. A resource has at most one link at a time.
///
/// The token grants a visitor with no key read-only access to exactly that
/// resource, whether or not it is private: an itinerary's detail, its tiles,
/// its export and its pace re-timed at a speed the visitor names, or a
/// collection's detail and tiles and the itineraries and zones it contains,
/// with what a share view needs to paint them, the organization that owns the
/// resource and the layer and activity catalogs. It never authorizes a write or
/// any other resource. Presented in `X-Share-Token`, or in the reserved
/// `share_token` query parameter, it replaces the key rather than accompanying
/// it. Rotating or removing the link has Mountaya refuse the token from the
/// next request on; an answer a shared cache already holds for it is served
/// until its lifetime runs out, as the rotation and the removal state. While
/// the owning organization's agreement does not include Map Publishing the link
/// resolves to nothing, answering `401` exactly as a removed one does, and it
/// resolves again once the agreement includes Map Publishing.
///
/// Reading, minting, rotating and removing a link all take a write role in the
/// organization that owns the resource: handing a link out and breaking every
/// URL already sent both act on people outside the organization. A member who
/// can only view the resource cannot read its link, and neither can another
/// organization's key that sees the resource only because it is public, so a
/// link never outlives the publisher making it private. Treat the token as a
/// secret: anyone holding it reads what it opens.
final class ShareLink {
  /// Creates a `ShareLink` from the properties it is given.
  const ShareLink({required this.share_token, required this.created_at});

  /// The share credential: the literal prefix `share_` followed by 32 lowercase
  /// hexadecimal characters.
  final core.String share_token;

  /// When this token was minted: when the link was first made, or last rotated.
  final core.DateTime created_at;

  /// Reads a `ShareLink` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static ShareLink fromJson(core.Object? json) {
    final map = wire.object(json);
    return ShareLink(
      share_token: wire.field(map, 'share_token', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'share_token': share_token,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ShareLink &&
          other.share_token == share_token &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([share_token, created_at]);
}
