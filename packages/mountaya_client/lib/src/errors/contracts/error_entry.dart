import 'package:meta/meta.dart';

import '../../generated/api_error_code.dart';

/// One entry of a failure envelope: one failed validation of a REST request, or one GraphQL error
/// of a Data API answer.
///
/// [message] is written for a person, in the language `Accept-Language` asked for, and free to
/// change; [code] is what a program branches on.
@immutable
final class ErrorEntry {
  /// An entry saying [message], coded [code], about the field at [path].
  const ErrorEntry({required this.message, this.code, this.path});

  /// The failure, described for a person.
  final String message;

  /// The machine-readable code the entry carries under `extensions.code`, kept exactly as sent
  /// whether or not a surface declares it, or `null` where the entry carries none.
  final ApiErrorCode? code;

  /// Where the field the entry is about sits, from the root of the request or of the result, each
  /// step a `String` key or an `int` index, or `null` where the entry is about no field.
  ///
  /// An empty path is not an absent one.
  final List<Object>? path;

  @override
  bool operator ==(Object other) =>
      other is ErrorEntry &&
      other.message == message &&
      other.code == code &&
      _samePath(other.path, path);

  @override
  int get hashCode => Object.hash(
    message,
    code,
    path == null ? null : Object.hashAll(path ?? const []),
  );

  @override
  String toString() =>
      'ErrorEntry(message: $message, code: $code, path: $path)';
}

bool _samePath(List<Object>? a, List<Object>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
