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

/// Why a stream ended with a `reconnect` event. A stream ends when the
/// credential it was opened with does, or when the server cannot keep
/// delivering it, and says which way it ended, so a client knows to reopen it
/// at once, with a fresh credential where the credential ended (a new session
/// token, or a new sign-in to Mountaya's web application), rather than treat
/// the close as a failure.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const StreamReconnectReason(core.String value)
    implements core.String {
  /// The session token the stream was opened with reached its expiry, or, in
  /// Mountaya's web application, the sign-in session the stream was opened
  /// under did.
  static const StreamReconnectReason credentialExpired = StreamReconnectReason(
    'credential-expired',
  );

  /// The publishable key the stream was opened with was revoked, its
  /// organization was canceled, the key lost the scope the stream takes, or its
  /// organization lost Embedded Studio, or the Map Studio a collaboration or
  /// organization stream needs beside it; in Mountaya's web application, the
  /// sign-in session the stream was opened under was signed out, revoked or
  /// expired.
  static const StreamReconnectReason credentialRevoked = StreamReconnectReason(
    'credential-revoked',
  );

  /// The server could not keep delivering this stream's events, because the
  /// reader fell behind or the server's subscription was lost. Reopen at once
  /// with `Last-Event-ID`, with the credential already held, and the durable
  /// events written in between are replayed, so nothing durable is missed.
  static const StreamReconnectReason interrupted = StreamReconnectReason(
    'interrupted',
  );

  /// Reads a `StreamReconnectReason` from its wire value, which may be one this
  /// build has never seen.
  static StreamReconnectReason fromJson(core.Object? json) =>
      StreamReconnectReason(wire.string(json));
}
