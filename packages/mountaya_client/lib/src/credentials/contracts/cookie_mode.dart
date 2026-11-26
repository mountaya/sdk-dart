/// Whether a request asks for the visitor's cookies (`transport.browser.cookie-mode`).
enum CookieMode {
  /// The request carries the cookies the credential's source answers.
  include,

  /// The request carries none.
  omit,
}
