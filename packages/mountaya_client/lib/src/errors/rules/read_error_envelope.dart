import 'dart:convert';

import '../../generated/api_error_code.dart';
import '../contracts/error_entry.dart';
import '../contracts/error_envelope.dart';

/// Returns what a failing answer's [body] carries, or nothing where it is no JSON object.
///
/// A body is read for what it holds and refused for nothing: an answer whose body is no JSON, or
/// whose `errors` are no list, carries no entry, and the error raised from it is still the one its
/// status names.
ErrorEnvelope readErrorEnvelope(List<int> body) {
  Object? decoded;
  try {
    decoded = body.isEmpty
        ? null
        : utf8.decoder.fuse(json.decoder).convert(body);
  } on FormatException {
    decoded = null;
  }
  return decoded is Map<String, Object?>
      ? readErrorEnvelopeOf(decoded)
      : const ErrorEnvelope();
}

/// Returns what a body already read as a JSON object carries.
ErrorEnvelope readErrorEnvelopeOf(Map<String, Object?> members) {
  final listed = members['errors'];
  final errors = <ErrorEntry>[
    if (listed is List<Object?>)
      for (final value in listed) ?errorEntryOf(value),
  ];
  final extensions = members['extensions'];
  final metadata = extensions is Map<String, Object?>
      ? extensions['metadata']
      : null;
  return ErrorEnvelope(
    errors: errors,
    hasErrors: listed != null,
    metadata: metadata,
  );
}

/// Returns one member of `errors` as an entry, or `null` where it is no object with a string
/// `message`.
///
/// Its code is its `extensions.code` where that is a string, kept as sent whether or not a
/// surface declares it, and its path is kept only where
/// every step of it is a string or a whole number.
ErrorEntry? errorEntryOf(Object? value) {
  if (value is! Map<String, Object?>) return null;
  final message = value['message'];
  if (message is! String) return null;
  final extensions = value['extensions'];
  final code = extensions is Map<String, Object?> ? extensions['code'] : null;
  return ErrorEntry(
    message: message,
    code: code is String ? ApiErrorCode(code) : null,
    path: _path(value['path']),
  );
}

List<Object>? _path(Object? steps) {
  if (steps is! List<Object?>) return null;
  final path = <Object>[];
  for (final step in steps) {
    switch (step) {
      case final String key:
        path.add(key);
      case final int index:
        path.add(index);
      case final double number
          when number == number.truncateToDouble() && number.isFinite:
        path.add(number.toInt());
      default:
        return null;
    }
  }
  return path;
}
