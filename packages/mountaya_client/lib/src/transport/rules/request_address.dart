import '../../errors/contracts/mountaya_exception.dart';
import 'encode_path_segment.dart';

/// A parameter a path template names, `{name}`, its name the first group.
final RegExp _pathParameter = RegExp(r'\{([^}/]+)\}');

/// Returns the address one request goes to: its surface's [origin], the [path] template with each
/// `{name}` replaced by its parameter, one path segment, and the [query], each name and value
/// percent-encoded.
///
/// An origin may carry a path of its own, such as a proxy's prefix, which the request's path
/// follows. A query value that is `null` is left out, a list is one pair per item, and every other
/// value is written as its string. A parameter the template names and the call does not give is a
/// `ConfigurationException`.
Uri requestAddress(
  Uri origin,
  String path, {
  Map<String, String> pathParameters = const {},
  Map<String, Object?>? query,
}) {
  final filled = path.replaceAllMapped(_pathParameter, (match) {
    final name = match.group(1) ?? '';
    final value = pathParameters[name];
    if (value == null) {
      throw ConfigurationException(
        'The path `$path` names the parameter `$name`, and the call gives none: pass it.',
      );
    }
    return encodePathSegment(value);
  });
  final buffer = StringBuffer(_withoutTrailingSlash(origin.toString()));
  if (!filled.startsWith('/')) buffer.write('/');
  buffer.write(filled);
  final pairs = <String>[];
  query?.forEach((name, value) {
    if (value == null) return;
    if (value is Iterable<Object?>) {
      for (final item in value) {
        if (item != null) pairs.add(_pair(name, item));
      }
    } else {
      pairs.add(_pair(name, value));
    }
  });
  if (pairs.isNotEmpty) buffer.write('?${pairs.join('&')}');
  return Uri.parse(buffer.toString());
}

String _pair(String name, Object value) =>
    '${encodePathSegment(name)}=${encodePathSegment(_written(value))}';

String _written(Object value) => switch (value) {
  final DateTime instant => instant.toUtc().toIso8601String(),
  _ => value.toString(),
};

String _withoutTrailingSlash(String text) {
  var end = text.length;
  while (end > 0 && text.codeUnitAt(end - 1) == 0x2f) {
    end -= 1;
  }
  return text.substring(0, end);
}
