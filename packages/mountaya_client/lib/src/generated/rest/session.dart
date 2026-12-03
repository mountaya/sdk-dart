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

/// A short-lived session, minted by exchanging a secret key for one and bound
/// to the publishable key named in the request, to the surface named there, and
/// to the user named there, if any. Its `sess_` token is what a browser surface
/// authenticates with, what decides whether a read is served the draft or the
/// published snapshot, and, when it names a user, what lets a request act as
/// that member.
///
/// This is the session, not the credential. `SessionToken` is the name of the
/// security scheme a request authenticates with; this schema is what
/// `postSession` answers, and it carries that token at `token` alongside the
/// expiry to read instead of assuming one.
final class Session {
  /// Creates a `Session` from the properties it is given.
  const Session({
    required this.expires_at,
    required this.user_id,
    required this.token,
  });

  /// When the token stops being accepted: at most five minutes after the
  /// request, and sooner when `postSession` returned a token it minted moments
  /// earlier for the same publishable key, surface and user. There is no
  /// refresh operation: a new one is minted from the caller's own backend
  /// before this passes. Read this field rather than assuming the five minutes,
  /// so a client never holds a token past its end.
  final core.DateTime expires_at;

  /// The user the token names, the `user_id` the request asked for, or null for
  /// a token minted without one. A token naming a user is what lets a request
  /// act as that user: every operation whose `x-acting-user` is `required`
  /// refuses a token that names none with a `401`. A token naming none writes
  /// nothing and reads what the publishable key alone does, the published
  /// snapshot and public-only listings; one minted for `api` also makes the
  /// `management` reads, and one minted for `studio-embedded` does not.
  final core.String? user_id;

  /// The session token. Send it back verbatim in `X-Session-Token`. It is
  /// OPAQUE to a client: the `sess_` prefix is the only part of it this
  /// contract fixes for one. Do not parse it, do not derive an expiry from it,
  /// and read `expires_at` beside it instead. Mountaya's own SDKs read the
  /// surface it was minted for from it, so an Embedded Studio refuses a token
  /// minted for another surface before it sends anything.
  final core.String token;

  /// Reads a `Session` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Session fromJson(core.Object? json) {
    final map = wire.object(json);
    return Session(
      expires_at: wire.field(map, 'expires_at', wire.dateTime),
      user_id: wire.fieldOrNull(map, 'user_id', wire.string),
      token: wire.field(map, 'token', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'expires_at': wire.writeDateTime(expires_at),
    'user_id': user_id,
    'token': token,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Session &&
          other.expires_at == expires_at &&
          other.user_id == user_id &&
          other.token == token);

  @core.override
  core.int get hashCode => core.Object.hashAll([expires_at, user_id, token]);
}
