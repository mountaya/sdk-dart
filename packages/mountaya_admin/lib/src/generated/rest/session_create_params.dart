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

import 'package:mountaya_client/src/generated/rest/session_surface.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// Parameters for creating a session. Requires a valid publishable key value,
/// and names the user the session acts as where it will act as one.
final class SessionCreateParams {
  /// Creates a `SessionCreateParams` from the properties it is given.
  const SessionCreateParams({
    required this.publishable_key,
    this.user_id,
    this.surface,
  });

  /// The publishable key value to bind the session to. Always the `pk_` prefix
  /// followed by 32 lowercase hexadecimal characters, 35 in all, the shape
  /// every key is minted with.
  final core.String publishable_key;

  /// The user the session acts as, which your backend asserts: a member of the
  /// publishable key's organization, or a user whose invitation to it is still
  /// pending, matched by an address the user's account has verified. The token
  /// is signed with it, and every operation whose `x-acting-user` is `required`
  /// acts as the user the token names, so a page holding the token acts as this
  /// user and nobody else. A `management` read under the token is answered only
  /// while this user holds the role that read asks of a member of the
  /// organization. The session governs the members with at most an admin's say,
  /// whoever it names: a session naming the owner is answered as an admin's on
  /// the owner's own acts, which are made only signed in to Mountaya's web
  /// application. A user who is neither a member nor invited answers `403`, the
  /// same answer whether or not the user exists, and nothing is minted.
  ///
  /// Omitted, the session is minted without `user_id`, and no operation whose
  /// `x-acting-user` is `required` accepts it. Whatever its surface, it reads
  /// what the publishable key alone does: the last published snapshot and never
  /// a draft, and public-only listings. Minted for `api` it also makes every
  /// `management` read its key's `management` scope allows, so a session minted
  /// without `user_id` for a key carrying `management` stays on your own
  /// backend, and one you hand to a page is minted for a key without
  /// `management`; minted for `studio-embedded`, for an Embedded Studio's
  /// read-only viewer, it makes no `management` read, which answers it `401`.
  /// Name a member when a backend or a viewer must read drafts. A malformed
  /// value, or the nil UUID, is a `400` naming the field.
  final core.String? user_id;

  /// The surface the session is minted for, which it keeps for its whole life.
  /// Omitted, it is `api`, the surface of your own clients.
  ///
  /// Ask for `studio-embedded` for every Embedded Studio you mount, the editor
  /// and its read-only viewer alike: it is the only session a `studio-embedded`
  /// operation accepts, and what the studio then reaches on the Data API and
  /// the Tile API is recorded as `studio-embedded` usage and never counted
  /// toward the organization's limits, allowances or invoice. It is minted only
  /// for a publishable key that reaches the `studio-embedded` scope, and a key
  /// that does not is a `403`, and only for an organization that holds Embedded
  /// Studio, one that does not being the `402` a `studio-embedded` operation
  /// answers. It may name a member, for the editor, or be minted without
  /// `user_id`, for a viewer that only reads, which is then served what the
  /// publishable key alone is: published content and never a draft, and the
  /// organization's private resources only by their id, never in a listing.
  ///
  /// `mcp` is minted only for Mountaya's MCP server, and asked for here it is a
  /// `403`.
  final SessionSurface? surface;

  /// Reads a `SessionCreateParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SessionCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return SessionCreateParams(
      publishable_key: wire.field(map, 'publishable_key', wire.string),
      user_id: wire.fieldOrNull(map, 'user_id', wire.string),
      surface: wire.fieldOrNull(map, 'surface', SessionSurface.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'publishable_key': publishable_key,
    'user_id': ?user_id,
    'surface': ?surface,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SessionCreateParams &&
          other.publishable_key == publishable_key &&
          other.user_id == user_id &&
          other.surface == surface);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([publishable_key, user_id, surface]);
}
