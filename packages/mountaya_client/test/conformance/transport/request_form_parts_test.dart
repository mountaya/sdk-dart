import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/write_form_body.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// `transport.request.form-parts`: the case's `parts` written through the transport's own
/// `multipart/form-data` writer, a text part as a field and a file part as a file holding the
/// case's text with the file name and the media type it gives, and the body read back part by part,
/// each answered under the form field its `Content-Disposition` names with that header's value as
/// written and its `Content-Type`, null where it carries none.
///
/// The writer puts the text parts before the file parts, which the fixture leaves to it by keying
/// the parts by field.
void main() {
  conformance('transport.request.form-parts', (c) {
    final fields = <String, String>{};
    final files = <String, MultipartFile>{};
    for (final item in c.inputMap['parts'] as List<Object?>) {
      final part = item as Map<String, Object?>;
      final name = part['name'] as String;
      if (fields.containsKey(name) || files.containsKey(name)) {
        fail('two parts fill the field `$name`, which a body holds once');
      }
      switch (part) {
        case {'text': final String text}:
          fields[name] = text;
        case {'file': final String content}:
          files[name] = MultipartFile(
            bytes: utf8.encode(content),
            filename: part['filename'] as String?,
            contentType: part['contentType'] as String?,
          );
        default:
          fail('a part holds `text` or `file`: $part');
      }
    }
    final (contentType, bytes) = writeFormBody(
      MultipartBody(fields: fields, files: files),
    );
    expectAgrees({'parts': _parts(contentType, bytes)}, c.expect);
  });
}

/// Each part of the body [bytes] the `Content-Type` [contentType] names the boundary of, keyed by
/// the form field its `Content-Disposition` names: that header's value and the part's own
/// `Content-Type`, null where it carries none.
Map<String, Object?> _parts(String contentType, List<int> bytes) {
  const prefix = 'multipart/form-data; boundary=';
  if (!contentType.startsWith(prefix)) fail('no form body: $contentType');
  final boundary = '--${contentType.substring(prefix.length)}';
  final body = utf8.decode(bytes);
  if (!body.endsWith('$boundary--\r\n')) fail('the body is not closed');
  final parts = <String, Object?>{};
  final sections = body.split('$boundary\r\n').skip(1);
  for (final section in sections) {
    final end = section.indexOf('\r\n\r\n');
    if (end < 0) fail('a part holds no blank line after its headers');
    String? disposition;
    String? type;
    for (final line in section.substring(0, end).split('\r\n')) {
      final colon = line.indexOf(': ');
      if (colon < 0) fail('a header line holds no name: $line');
      final value = line.substring(colon + 2);
      switch (line.substring(0, colon).toLowerCase()) {
        case 'content-disposition':
          disposition = value;
        case 'content-type':
          type = value;
        default:
          fail('a part carries a header the writer does not write: $line');
      }
    }
    if (disposition == null) fail('a part carries no Content-Disposition');
    final named = RegExp(r'; name="([^"]*)"').firstMatch(disposition);
    if (named == null) fail('no form field is named in $disposition');
    final field = (named[1] ?? '')
        .replaceAll('%22', '"')
        .replaceAll('%0D', '\r')
        .replaceAll('%0A', '\n');
    parts[field] = {'contentType': type, 'disposition': disposition};
  }
  return parts;
}
