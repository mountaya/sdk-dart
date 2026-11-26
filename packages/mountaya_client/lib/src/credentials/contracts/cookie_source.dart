/// The source of the `Cookie` header a request to the given address carries for a share-link
/// visitor, or `null` where it carries none (`transport.browser.cookie-mode`).
///
/// It is synchronous, since a map's renderer asks for a request's headers and cannot await. Where
/// the visitor's session lives, a WebView's cookie store or the app's own, is the app's to know,
/// and the client reads no ambient cookie of its own.
typedef CookieSource = String? Function(Uri url);
