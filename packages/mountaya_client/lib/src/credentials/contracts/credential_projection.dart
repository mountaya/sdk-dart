import 'package:meta/meta.dart';

import 'cookie_source.dart';

/// What a credential sends to one request: its headers and the language, and the source of the
/// visitor's cookies where the request asks for them.
@immutable
final class CredentialProjection {
  /// A projection of [headers], with the [cookies] the request asks for.
  const CredentialProjection(this.headers, {this.cookies});

  /// The headers the credential and the language send.
  final Map<String, String> headers;

  /// The source of the visitor's `Cookie`, or `null` where the request asks for none.
  final CookieSource? cookies;
}
