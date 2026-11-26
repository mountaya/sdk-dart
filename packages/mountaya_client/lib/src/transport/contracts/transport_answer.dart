import 'dart:typed_data';

import 'package:meta/meta.dart';

/// One attempt's answer, its body read whole and its header names in lower case.
@immutable
final class TransportAnswer {
  /// An answer of [status] with [headers], its body the [chunks] the network handed over.
  TransportAnswer(this.status, this.headers, this.chunks);

  /// The answer's status.
  final int status;

  /// The answer's headers, their names in lower case.
  final Map<String, String> headers;

  /// The answer's body as the network handed it over, chunk by chunk and in order, none of them
  /// copied: a body decoded off the calling isolate is handed over from these (SPEC.md section 4).
  final List<Uint8List> chunks;

  /// The answer's body in one list, joined from [chunks] the first time it is read; a body of one
  /// chunk is that chunk.
  late final Uint8List body = _joined(chunks, length);

  /// The body's length in bytes.
  late final int length = chunks.fold(
    0,
    (total, chunk) => total + chunk.length,
  );

  /// Whether the status is a success.
  bool get isSuccess => status >= 200 && status < 300;

  /// The value of the header [name], read without regard to case.
  String? header(String name) => headers[name.toLowerCase()];
}

Uint8List _joined(List<Uint8List> chunks, int length) {
  if (chunks.length == 1) return chunks.single;
  final joined = Uint8List(length);
  var offset = 0;
  for (final chunk in chunks) {
    joined.setRange(offset, offset + chunk.length, chunk);
    offset += chunk.length;
  }
  return joined;
}
