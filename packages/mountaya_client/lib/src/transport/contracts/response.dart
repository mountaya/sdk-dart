import 'package:meta/meta.dart';

import '../rules/header_value.dart';

/// What a REST or Tile operation answered (SPEC.md section 3): its envelope's `data` and
/// `extensions.metadata`, decoded, with the answer's status, its request id and its headers.
@immutable
final class Response<D, M> {
  /// A response as the transport read it.
  const Response({
    required this.data,
    required this.metadata,
    required this.status,
    required this.headers,
    this.requestId,
  });

  /// The envelope's `data`, decoded as the operation declares it.
  final D data;

  /// The envelope's `extensions.metadata`, decoded as the operation declares it.
  final M metadata;

  /// The answer's status.
  final int status;

  /// The answer's headers, their names in lower case.
  final Map<String, String> headers;

  /// The answer's `X-Request-Id`, exactly as sent.
  final String? requestId;

  /// The value of the header [name], its letters compared without regard to case, or `null` where
  /// the answer sent none: `response.header('X-Request-Id')`.
  String? header(String name) => headerValue(headers, name);

  /// The `Location` header, which a 201 declares.
  String? get location => headers['location'];

  /// The `ETag` header, where the answer sends one.
  ///
  /// A resource's own `etag` is read from its body, never rebuilt from this header.
  String? get etag => headers['etag'];
}
