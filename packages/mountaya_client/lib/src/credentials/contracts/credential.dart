/// The credentials a client authenticates its requests with (SPEC.md section 4).
///
/// The family is closed and never exhaustive: `abstract final` keeps every shape in this library,
/// and leaves a consumer's `switch` over a credential with a default arm, since a Flutter app has
/// no symbol for the secret-key shape to name.
library;

import 'package:meta/meta.dart';

import '../../errors/contracts/mountaya_exception.dart';
import '../../transport/contracts/operation_declaration.dart';
import '../rules/is_read_request.dart';
import '../rules/project_credential.dart';
import '../rules/resolve_session.dart';
import 'cookie_source.dart';
import 'session_token.dart';

part 'publishable_credential.dart';
part 'secret_credential.dart';
part 'share_credential.dart';

/// What the client authenticates its requests with, one class per shape the contract allows.
///
/// A session token accompanies a publishable key, so it rides on [Credential.publishable], and a
/// share token replaces a key, so [Credential.share] has nothing beside it: a combination the
/// server would misread cannot be built. Each member is checked when it is built: a missing one,
/// one holding a character no header carries, and one whose prefix is not its own are each a
/// `ConfigurationException` before any request carrying it leaves the process. The check is the
/// prefix, never the length.
///
/// ```dart
/// Mountaya(credential: .publishable(key: 'pk_…', sessionToken: .source(sessions)))
/// ```
abstract final class Credential {
  const Credential._();

  /// A publishable key (`pk_`), which is safe to ship in an app, and the session token (`sess_`)
  /// that accompanies it, where it has one.
  factory Credential.publishable({
    required String key,
    SessionToken? sessionToken,
  }) = PublishableCredential;

  /// A share-link visitor's token (`share_`), which reads a shared resource and writes nothing,
  /// and the source of the visitor's own `Cookie` where the link rides the visitor's session.
  factory Credential.share({required String token, CookieSource? cookies}) =
      ShareCredential;

  /// The credential separate parts make, such as a key read from configuration and a share token
  /// read from a link.
  ///
  /// A share token replaces the key, so where one is given it is the whole credential and the
  /// other parts are not sent: an empty one beside a key is refused as a missing share token, never
  /// read as a fall back to the key. Otherwise the publishable key carries the session token beside
  /// it. A secret key is never one of the parts.
  factory Credential({
    String? publishableKey,
    SessionToken? sessionToken,
    String? shareToken,
  }) {
    if (shareToken != null) return ShareCredential(token: shareToken);
    if (publishableKey != null) {
      return PublishableCredential(
        key: publishableKey,
        sessionToken: sessionToken,
      );
    }
    if (sessionToken != null) {
      throw ConfigurationException(
        'A session token accompanies a publishable key, and is refused alone: pass the publishable '
        'key beside it.',
      );
    }
    throw ConfigurationException(
      'No credential: pass a publishable key or a share token.',
    );
  }

  /// Returns the headers this credential and [language] send to an operation that declares what
  /// [declaration] says, called by [method], on a request and on an event stream's open alike, or
  /// throws `ConfigurationException` where the operation does not take them
  /// (`transport.credentials`).
  ///
  /// The refusals are the server's own answers, given before the request leaves: a secret key
  /// anywhere but the operation it authenticates, a share token where the operation takes none, a
  /// missing session token where the operation requires one, and a token minted without `user_id`
  /// where the operation acts as one. An operation that takes no credential is sent none and refuses
  /// none, and is sent the language all the same. The language is [language], or `*` where it is
  /// `null`, which asks for no language in particular. A share token that asks for the visitor's
  /// cookies reads an operation that declares no share token on the visitor's session alone, one
  /// that requires a session token included, and is refused there on a write, as every write under
  /// a share token is: a read is an operation [declaration] declares one
  /// (`CredentialDeclaration.isRead`) or a [method] of `GET`, `HEAD` or `OPTIONS` in any letter
  /// case, and every other request a write. A session token read per request is read as it is now,
  /// and never waited for here; a request waits for a first one on its way.
  Map<String, String> headers(
    CredentialDeclaration declaration, {
    String? language,
    String method = 'GET',
  }) {
    checkCredential(this);
    checkLanguage(language);
    final session = switch (this) {
      PublishableCredential(:final sessionToken?) => resolveSession(
        sessionToken,
      ),
      _ => null,
    };
    return projectCredential(
      this,
      session,
      language,
      declaration,
      isRead: isReadRequest(method, declaration),
    ).headers;
  }
}
