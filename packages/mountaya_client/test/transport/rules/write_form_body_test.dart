import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/write_form_body.dart';
import 'package:test/test.dart';

/// A body of one file part of [contentType].
MultipartBody _file(String? contentType) => MultipartBody(
  files: {
    'file': MultipartFile(
      bytes: utf8.encode('<gpx/>'),
      filename: 'tour.gpx',
      contentType: contentType,
    ),
  },
);

void main() {
  test(
    "writes a part's media type as its caller wrote it, parameters included",
    () {
      final (contentType, bytes) = writeFormBody(
        _file('application/gpx+xml; charset=utf-8'),
      );
      expect(
        contentType,
        'multipart/form-data; boundary=MountayaFormBoundary7Hq2Xw',
      );
      expect(
        utf8.decode(bytes),
        '--MountayaFormBoundary7Hq2Xw\r\n'
        'Content-Disposition: form-data; name="file"; filename="tour.gpx"\r\n'
        'Content-Type: application/gpx+xml; charset=utf-8\r\n\r\n<gpx/>\r\n'
        '--MountayaFormBoundary7Hq2Xw--\r\n',
      );
    },
  );

  test('writes application/octet-stream where a file part names no media '
      'type, and none on a text part', () {
    final (_, bytes) = writeFormBody(
      MultipartBody(
        fields: const {'provider': 'gpx'},
        files: _file(null).files,
      ),
    );
    expect(
      utf8.decode(bytes),
      '--MountayaFormBoundary7Hq2Xw\r\n'
      'Content-Disposition: form-data; name="provider"\r\n\r\ngpx\r\n'
      '--MountayaFormBoundary7Hq2Xw\r\n'
      'Content-Disposition: form-data; name="file"; filename="tour.gpx"\r\n'
      'Content-Type: application/octet-stream\r\n\r\n<gpx/>\r\n'
      '--MountayaFormBoundary7Hq2Xw--\r\n',
    );
  });

  test(
    "refuses a part's media type no header carries, which would write headers of its own",
    () {
      for (final type in [
        'application/gpx+xml\r\nX-Injected: 1',
        'application/gpx+xml\nX-Injected: 1',
        'application/gpx+xml\rX-Injected: 1',
        'application/gpx+xml\r\n\r\n--MountayaFormBoundary7Hq2Xw',
        'application/gpx+xml\u{0}',
        'application/gpx+xml\t',
        'application/gpx+xml; name=café',
      ]) {
        expect(
          () => writeFormBody(_file(type)),
          throwsA(
            isA<ConfigurationException>().having(
              (error) => error.message,
              'message',
              allOf(contains('`file`'), isNot(contains('X-Injected'))),
            ),
          ),
          reason: jsonEncode(type),
        );
      }
    },
  );
}
