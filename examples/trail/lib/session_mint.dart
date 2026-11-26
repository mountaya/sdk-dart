/// How Trail asks for a session, which search needs.
library;

import 'dart:convert';
import 'dart:io';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// Posts to [address], `MOUNTAYA_SESSION_URL`, and reads the `Session` it answers: what
/// `postSession` mints for the publishable key, the JSON object it answers under `data`, as the
/// session server, `mise run trail:session`, answers it.
///
/// Your own backend answers the same.
///
/// It is the mint of Trail's `SessionTokenEngine`, which calls it again before the token expires.
/// A refusal fails with an [HttpException] naming the status, and the engine tries again on its
/// schedule.
Future<rest_schema.Session> mintSession(Uri address) async {
  final http = HttpClient();
  try {
    final request = await http.postUrl(address);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'The session server answered ${response.statusCode}.',
        uri: address,
      );
    }
    return rest_schema.Session.fromJson(jsonDecode(body));
  } finally {
    http.close();
  }
}
