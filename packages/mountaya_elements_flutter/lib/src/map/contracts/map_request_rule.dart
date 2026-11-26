import 'package:meta/meta.dart';

/// A rule for the requests a map's renderer makes for itself, for a style, a
/// tile, a sprite or a glyph: each request whose address [pattern] finds is
/// given [headers] as it leaves, the app's form of the native SDKs'
/// `transformRequest`.
///
/// ```dart
/// final map = MapEngine(
///   mountaya,
///   requestRules: [
///     MapRequestRule(
///       pattern: RegExp(r'^https://tiles\.example\.com/'),
///       headers: {'Authorization': 'Bearer abc'},
///     ),
///   ],
/// );
/// ```
///
/// A rule is a value the renderer hands MapLibre's own request hook, which
/// applies it to every request on the platform's side, since the hook cannot
/// call Dart for each tile. So [pattern] is read by the platform's regular
/// expressions, Java's on Android and ICU's on iOS: its source is handed over
/// as Dart writes it, a pattern matched without regard to case, on several
/// lines or with `.` across line ends handed over with the inline flag that
/// says so, and it is written in the syntax the three share. It finds an
/// address anywhere in it unless it is anchored, and one the platform cannot
/// read finds none. A rule sets headers and nothing else: no rule rewrites an
/// address.
///
/// Every rule a request's address finds applies, in the order the engine was
/// given them, and a header a rule sets stands over the client's credential,
/// language and `X-Mountaya-Client` and over the one an earlier rule set,
/// as a header the natives' `transformRequest` sets does. A header the
/// platform cannot send, a name or a value holding a character no header
/// carries, is left off. Two are equal where their patterns are written alike
/// and their headers are the same.
@immutable
final class MapRequestRule {
  /// A rule giving each request whose address [pattern] finds [headers].
  MapRequestRule({required this.pattern, required Map<String, String> headers})
    : headers = Map.unmodifiable(headers);

  /// What a request's address is searched with.
  final RegExp pattern;

  /// The headers a request the pattern finds is given, by name.
  final Map<String, String> headers;

  @override
  bool operator ==(Object other) =>
      other is MapRequestRule &&
      other.pattern.pattern == pattern.pattern &&
      other.pattern.isCaseSensitive == pattern.isCaseSensitive &&
      other.pattern.isMultiLine == pattern.isMultiLine &&
      other.pattern.isDotAll == pattern.isDotAll &&
      other.pattern.isUnicode == pattern.isUnicode &&
      _sameHeaders(other.headers, headers);

  @override
  int get hashCode => Object.hash(
    pattern.pattern,
    pattern.isCaseSensitive,
    pattern.isMultiLine,
    pattern.isDotAll,
    Object.hashAllUnordered([
      for (final entry in headers.entries) Object.hash(entry.key, entry.value),
    ]),
  );

  @override
  String toString() =>
      'MapRequestRule(pattern: ${pattern.pattern}, headers: '
      '${headers.keys.toList()})';
}

bool _sameHeaders(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}
