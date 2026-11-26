import '../../errors/contracts/mountaya_exception.dart';
import '../../transport/contracts/operation_declaration.dart';
import '../contracts/cookie_source.dart';
import '../contracts/credential.dart';
import '../contracts/credential_projection.dart';
import '../contracts/resolved_session.dart';
import '../contracts/session_token.dart';
import 'is_carried_header_value.dart';

/// The header a key, publishable or secret, is sent in.
const String apiKeyHeader = 'X-API-Key';

/// The header a session token is sent in, beside a publishable key.
const String sessionTokenHeader = 'X-Session-Token';

/// The header a share token is sent in, alone.
const String shareTokenHeader = 'X-Share-Token';

/// The header the client's language is sent in, on every request.
const String acceptLanguageHeader = 'Accept-Language';

/// The language a client given none sends, which asks for no language in particular.
const String anyLanguage = '*';

/// The header a share-link visitor's cookies are sent in.
const String cookieHeader = 'Cookie';

/// The prefix each kind of credential starts with, and what a reader calls it.
const List<(String, String)> _prefixes = [
  ('pk_', 'a publishable key'),
  ('sk_', 'a secret key'),
  ('sess_', 'a session token'),
  ('share_', 'a share token'),
];

/// Refuses a credential with a member that is missing, that holds a character no header carries,
/// or whose prefix is not its own, in that order and member by member: the key or the token
/// first, then the session token beside a key, where it is held as a value.
///
/// The prefix and never the length: a length check is a second copy of the server's format, and
/// the day the format widens it refuses a key the server accepts. A refusal never quotes the
/// value, which may be a secret.
void checkCredential(Credential credential) {
  switch (credential) {
    case PublishableCredential(:final key, :final sessionToken):
      _expect(key, 'pk_', 'The publishable key');
      switch (sessionToken) {
        case ValueSessionToken(:final token):
          checkSessionToken(token);
        case MintedSessionToken(:final token):
          checkSessionToken(token);
        default:
          break;
      }
    case ShareCredential(:final token):
      _expect(token, 'share_', 'The share token');
    case SecretCredential(:final key):
      _expect(key, 'sk_', 'The secret key');
    default:
      throw ArgumentError.value(credential, 'credential', 'no credential');
  }
}

/// Refuses a session token that is missing, that no header carries, or whose prefix is not
/// `sess_`.
void checkSessionToken(String token) =>
    _expect(token, 'sess_', 'The session token');

/// Refuses a language that is empty or white space alone, or that holds a character no header
/// carries.
///
/// A language left out is none, and sends nothing.
void checkLanguage(String? language) {
  if (language == null) return;
  if (isBlankHeaderValue(language)) {
    throw ConfigurationException(
      'The language is empty: pass a language tag such as `fr`, or leave the language out.',
    );
  }
  if (!isCarriedHeaderValue(language)) {
    throw ConfigurationException(
      'The language holds a control character or a character outside ASCII, which no header '
      'carries: pass a language tag such as `fr`.',
    );
  }
}

/// Returns [value] as a log may show it: the credential prefix it starts with, or nothing where it
/// starts with none, then an ellipsis.
String redactedCredential(String value) {
  for (final (prefix, _) in _prefixes) {
    if (value.startsWith(prefix)) return '$prefix…';
  }
  return '…';
}

/// Returns [token] as a log may show it: one held as a value by its prefix, one read per request
/// by where it is read from.
String redactedSessionToken(SessionToken token) => switch (token) {
  ValueSessionToken(:final token) => redactedCredential(token),
  MintedSessionToken(:final token) => redactedCredential(token),
  FunctionSessionToken() => 'function',
  SourceSessionToken() => 'source',
  _ => 'session token',
};

/// Returns what a checked [credential], with its session token as [session] read it for this
/// request, and a checked [language] send to an operation declaring [declaration], or refuses them
/// with `ConfigurationException`.
///
/// The language rides every projection, `*` where the client names none, an operation that takes
/// no credential included.
///
/// The operation's own declarations decide, in this order: a secret key where one does not
/// authenticate it, and every other credential where one does; a share token where it takes a
/// session; no session token where it requires one, the failed mint riding along as the refusal's
/// cause; a session token minted without `user_id` where it acts as one; and a share token where
/// it declares none. A share token that asks for the visitor's cookies sends them to every
/// operation that takes a credential, and a read of one that declares no share token is sent the
/// cookies alone, even where the operation requires a session token, since a session the visitor's
/// cookie holds is the server's to judge; every other request under it is a write, refused as every
/// write under a share token is. [isRead] is what tells a read (`isReadRequest`).
CredentialProjection projectCredential(
  Credential credential,
  ResolvedSession? session,
  String? language,
  CredentialDeclaration declaration, {
  required bool isRead,
}) {
  final headers = <String, String>{};
  if (declaration.takesNoCredential) {
    headers[acceptLanguageHeader] = language ?? anyLanguage;
    return CredentialProjection(headers);
  }
  CookieSource? cookies;
  switch (credential) {
    case PublishableCredential():
      _publishable(credential, session, declaration, headers);
    case ShareCredential():
      cookies = _share(credential, declaration, headers, isRead: isRead);
    case SecretCredential():
      _secret(credential, declaration, headers);
    default:
      throw ArgumentError.value(credential, 'credential', 'no credential');
  }
  headers[acceptLanguageHeader] = language ?? anyLanguage;
  return CredentialProjection(headers, cookies: cookies);
}

void _publishable(
  PublishableCredential credential,
  ResolvedSession? session,
  CredentialDeclaration declaration,
  Map<String, String> headers,
) {
  if (declaration.requiresSecretKey) {
    throw ConfigurationException(
      'This operation mints a session token, which a secret key alone authenticates, on a server: '
      'a publishable key cannot call it.',
    );
  }
  final token = session?.token;
  if (token == null) {
    if (declaration.requiresSession) {
      throw ConfigurationException(
        'This operation requires a session token beside the publishable key, and none is set.',
        cause: session?.mintError,
      );
    }
    headers[apiKeyHeader] = credential.key;
    return;
  }
  // Only a token whose user the client is told can be refused for naming none: one given as a
  // value or by a function is sent for the API to decide.
  if (declaration.actingUser == ActingUser.required &&
      session != null &&
      session.userKnown &&
      session.userId == null) {
    throw ConfigurationException(
      'This operation acts as the user its session token was minted for, and the token was minted '
      "without user_id: mint it with `postSession`'s `user_id` set to the user.",
    );
  }
  headers[apiKeyHeader] = credential.key;
  headers[sessionTokenHeader] = token;
}

CookieSource? _share(
  ShareCredential credential,
  CredentialDeclaration declaration,
  Map<String, String> headers, {
  required bool isRead,
}) {
  if (declaration.requiresSecretKey) {
    throw ConfigurationException(
      'This operation mints a session token, which a secret key alone authenticates, on a server: '
      'a share token cannot call it.',
    );
  }
  final cookies = credential.cookies;
  if (cookies != null && isRead && !declaration.acceptsShareToken) {
    // A read that takes no share token rides the visitor's own session alone, one that requires a
    // session token included: whether the visitor's cookie holds one is the server's to judge.
    return cookies;
  }
  if (declaration.requiresSession) {
    throw ConfigurationException(
      'This operation requires a session token, which accompanies a publishable key: a share token '
      'cannot call it.',
    );
  }
  if (declaration.acceptsShareToken) {
    headers[shareTokenHeader] = credential.token;
    return cookies;
  }
  throw ConfigurationException(
    'A share token reads a shared resource and writes nothing, and this operation does not take '
    'one.',
  );
}

void _secret(
  SecretCredential credential,
  CredentialDeclaration declaration,
  Map<String, String> headers,
) {
  if (!declaration.requiresSecretKey) {
    throw ConfigurationException(
      'A secret key authenticates only the operation that mints a session token, and the API '
      'answers it anywhere else as if no credential had been sent.',
    );
  }
  headers[apiKeyHeader] = credential.key;
}

/// Refuses a member that is missing, that no header carries, or whose prefix is not [prefix], in
/// that order, so an empty key is named as missing rather than as a wrong prefix.
void _expect(String value, String prefix, String part) {
  final expected = _prefixes
      .firstWhere(
        (entry) => entry.$1 == prefix,
        orElse: () => (prefix, 'this part'),
      )
      .$2;
  if (isBlankHeaderValue(value)) {
    throw ConfigurationException(
      '$part is empty or whitespace alone, which is a missing one: pass $expected.',
    );
  }
  if (!isCarriedHeaderValue(value)) {
    throw ConfigurationException(
      '$part holds a control character or a character outside ASCII, which no header carries: '
      'pass $expected as it was issued.',
    );
  }
  if (value.startsWith(prefix)) return;
  final buffer = StringBuffer('$part starts with `$prefix`');
  for (final (found, called) in _prefixes) {
    if (value.startsWith(found)) {
      buffer.write(
        ", and the one given starts with `$found`, which is $called's",
      );
      break;
    }
  }
  buffer.write(': pass $expected here.');
  throw ConfigurationException(buffer.toString());
}
