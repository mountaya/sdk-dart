import 'dart:typed_data';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

void main() {
  test('a header of a file is read by its name in any letter case', () {
    final file = BinaryResponse(
      bytes: Uint8List(0),
      headers: const {'content-disposition': 'attachment; filename="tour.gpx"'},
    );
    expect(
      file.header('Content-Disposition'),
      'attachment; filename="tour.gpx"',
    );
    expect(file.header('X-Request-Id'), isNull);
  });
}
