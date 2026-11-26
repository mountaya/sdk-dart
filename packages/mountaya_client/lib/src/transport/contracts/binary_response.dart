import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../rules/header_value.dart';

/// The content type a file is read as where its answer names none.
const String octetStream = 'application/octet-stream';

/// What an operation that answers with a file returns: its bytes, the content type the server
/// chose for them, and what the answer's status and headers say of it.
///
/// The export answers in one of several formats, and the content type is how a caller tells which
/// one arrived without guessing from the bytes.
@immutable
final class BinaryResponse {
  /// A response as the transport read it, such as a test's stand-in for one the API sent.
  const BinaryResponse({
    required this.bytes,
    this.contentType = 'application/octet-stream',
    this.status = 200,
    this.headers = const {},
    this.requestId,
  });

  /// The file, exactly as the server sent it.
  final Uint8List bytes;

  /// The answer's `Content-Type`, such as `application/gpx+xml`, or `application/octet-stream`
  /// where the answer names none.
  final String contentType;

  /// The success status the file arrived with.
  final int status;

  /// The answer's headers, their names in lower case.
  final Map<String, String> headers;

  /// The answer's `X-Request-Id`, exactly as sent, or `null` where it sent none.
  final String? requestId;

  /// The value of the header [name], its letters compared without regard to case, or `null` where
  /// the answer sent none: an export's `Content-Disposition`, which names its file.
  String? header(String name) => headerValue(headers, name);

  @override
  bool operator ==(Object other) {
    if (other is! BinaryResponse ||
        other.contentType != contentType ||
        other.status != status ||
        other.requestId != requestId ||
        other.bytes.length != bytes.length ||
        other.headers.length != headers.length) {
      return false;
    }
    for (var index = 0; index < bytes.length; index += 1) {
      if (other.bytes[index] != bytes[index]) return false;
    }
    for (final MapEntry(:key, :value) in headers.entries) {
      if (other.headers[key] != value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(bytes),
    contentType,
    status,
    requestId,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in headers.entries) (key, value),
    ]),
  );

  @override
  String toString() =>
      'BinaryResponse(${bytes.length} bytes, contentType: $contentType, status: $status, '
      'requestId: $requestId)';
}
