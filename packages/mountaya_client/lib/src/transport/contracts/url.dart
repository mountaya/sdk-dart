/// A web address as it was written: a value the contract types `format: uri`, or the Data API's
/// `URL` scalar, held as its text and never rewritten (SPEC.md section 3).
///
/// An answer's is the text the wire sent, whatever it holds: one with no scheme, a path or a host
/// alone, and one Dart's `Uri` would write otherwise, lowercasing its scheme and its host,
/// dropping a scheme's default port, resolving its dot segments or escaping a percent sign that
/// begins no escape, are kept exactly as sent and never fail the answer they arrive in. One a
/// caller builds into a request is held to a scheme, a colon and at least one more character,
/// none a line break, and one with no scheme, a path such as `/v1/x` or a host such as
/// `www.example.com`, is refused with `ConfigurationException` as the request's body is written,
/// before any request leaves.
///
/// It is an extension type over its text, erased at run time, so it reads, prints and compares as
/// the `String` it holds, and `is` cannot tell it from one; `Uri.tryParse` reads it as an address
/// where a caller needs its parts.
///
/// ```dart
/// const link = rest_schema.WaypointLink(
///   label: 'Refuge du Goûter',
///   url: Url('https://www.refugedugouter.ffcam.fr'),
/// );
/// ```
extension type const Url(String text) implements String {}
