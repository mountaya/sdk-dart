import '../../transport/contracts/operation_declaration.dart';
import '../contracts/cookie_mode.dart';
import '../contracts/credential.dart';

/// Returns whether a request under [credential] to an operation declaring [declaration] asks for
/// the visitor's cookies (`transport.browser.cookie-mode`): only under a share token that asks for
/// them, and never to an operation that takes no credential.
///
/// A key never asks for cookies, publishable or secret, with a session token or without: a
/// cookie's broader session would outrank it.
CookieMode requestCookieMode(
  Credential credential,
  CredentialDeclaration declaration,
) => switch (credential) {
  ShareCredential(cookies: _?) when !declaration.takesNoCredential =>
    CookieMode.include,
  _ => CookieMode.omit,
};
