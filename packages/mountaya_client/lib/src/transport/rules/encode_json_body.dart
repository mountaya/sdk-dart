import 'dart:convert';
import 'dart:typed_data';

/// The encoder that writes JSON text straight into its UTF-8 bytes.
final JsonUtf8Encoder _encoder = JsonUtf8Encoder();

/// Returns [json] as the UTF-8 bytes of its JSON text, a JSON request body (SPEC.md section 4).
///
/// The bytes are those `utf8.encode(jsonEncode(json))` answers, written in one pass, so no string
/// of the whole body is built on the way to them. A value JSON cannot hold throws
/// `JsonUnsupportedObjectError`, as `jsonEncode` does.
Uint8List encodeJsonBody(Object? json) {
  final bytes = _encoder.convert(json);
  return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
}
