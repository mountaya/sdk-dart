import 'dart:convert';
import 'dart:typed_data';

import '../../credentials/rules/is_carried_header_value.dart';
import '../../errors/contracts/mountaya_exception.dart';
import '../contracts/binary_response.dart';
import '../contracts/operation_caller.dart';

/// The boundary a body takes where no part holds it.
const String _baseBoundary = 'MountayaFormBoundary7Hq2Xw';

/// Returns [body] as one `multipart/form-data` body and the `Content-Type` that names its boundary,
/// the text parts first and the file parts after them, each in its order.
///
/// The boundary is the same for every body but where a part's bytes hold it, which lengthens it
/// until none does, so two writes of the same parts send the same bytes.
///
/// A file part's media type is written as a header of the part, `application/octet-stream` where
/// its caller gives none, which RFC 7578 has a sender write for a file of no known type, since a
/// part that names none is read as `text/plain`; a text part carries none. One no header carries
/// is refused with `ConfigurationException` before any request: a line break in it would write a
/// header of the caller's choosing into the part, or close the part and open another. A name and
/// a file name are written inside quotes, a quote and a line break percent-encoded
/// (`transport.request.form-parts`).
(String, Uint8List) writeFormBody(MultipartBody body) {
  for (final MapEntry(:key, :value) in body.files.entries) {
    if (value.contentType case final type? when !isCarriedHeaderValue(type)) {
      throw ConfigurationException(
        'The media type of the part `${_escaped(key)}` holds a control character or a character '
        'outside ASCII, which no header carries: pass a media type such as '
        '`application/gpx+xml`.',
      );
    }
  }
  final parts = <(String, Map<String, String>, List<int>)>[
    for (final MapEntry(:key, :value) in body.fields.entries)
      (key, const {}, utf8.encode(value)),
    for (final MapEntry(:key, :value) in body.files.entries)
      (
        key,
        {'filename': ?value.filename, 'type': value.contentType ?? octetStream},
        value.bytes,
      ),
  ];
  var boundary = _baseBoundary;
  while (parts.any((part) => _holds(part.$3, utf8.encode(boundary)))) {
    boundary += 'x';
  }
  final bytes = BytesBuilder(copy: false);
  for (final (name, file, content) in parts) {
    bytes.add(utf8.encode('--$boundary\r\n'));
    final disposition = StringBuffer(
      'Content-Disposition: form-data; name="${_escaped(name)}"',
    );
    if (file['filename'] case final filename?) {
      disposition.write('; filename="${_escaped(filename)}"');
    }
    bytes.add(utf8.encode('$disposition\r\n'));
    if (file['type'] case final type?) {
      bytes.add(utf8.encode('Content-Type: $type\r\n'));
    }
    bytes
      ..add(utf8.encode('\r\n'))
      ..add(content)
      ..add(utf8.encode('\r\n'));
  }
  bytes.add(utf8.encode('--$boundary--\r\n'));
  return ('multipart/form-data; boundary=$boundary', bytes.takeBytes());
}

bool _holds(List<int> bytes, List<int> marker) {
  if (marker.isEmpty || bytes.length < marker.length) return false;
  for (var start = 0; start <= bytes.length - marker.length; start++) {
    var found = true;
    for (var i = 0; i < marker.length; i++) {
      if (bytes[start + i] != marker[i]) {
        found = false;
        break;
      }
    }
    if (found) return true;
  }
  return false;
}

/// A name inside its quotes, a quote and a line break percent-encoded as HTML's form encoding
/// writes them.
String _escaped(String name) =>
    name.replaceAll('"', '%22').replaceAll('\r', '%0D').replaceAll('\n', '%0A');
