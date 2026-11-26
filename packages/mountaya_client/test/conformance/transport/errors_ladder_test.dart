import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.errors.ladder`: the class a failure raises, read off the call the client made.
///
/// A REST read answered with the case's status and one entry coded the case's code, or with the
/// case's `body` as the text it carries in place of an envelope; a Data API operation answered 200
/// carrying errors, or that text, where the case names that surface; and a request that never
/// arrived where the case names no status.
void main() {
  conformance('transport.errors.ladder', (c) {
    final input = c.inputMap;
    final status = (input['status'] as num?)?.toInt();
    final code = input['code'] as String?;
    final surface = input['surface'] as String?;
    final body = input['body'] as String?;
    if (!{null, 'rest', 'tiles', 'data'}.contains(surface)) {
      fail('no surface is called `$surface`');
    }
    final name = onFakeTime((async) {
      final http = ScriptedClient([
        if (status == null)
          const Drop()
        else
          Answer(
            status,
            body: body == null ? errorBody(code) : utf8.encode(body),
          ),
      ]);
      final client = scriptedMountaya(
        http,
        credential: withSession,
        retry: noRetries,
      );
      final Future<Object?> call;
      if (surface == 'data') {
        call = client.query(
          modelDataOperation('directions'),
          input: const {},
          decodeResult: keep,
        );
      } else {
        if (body == null && status != null && status >= 200 && status < 300) {
          fail(
            'a success raises an error on the Data API, or where its body '
            'does not decode, alone',
          );
        }
        call = client.send(aRead, decodeData: keep, decodeMetadata: keep);
      }
      final settled = follow(async, call);
      final error = settled.error;
      if (error is! MountayaException) fail('the call settled with $error');
      return error.name;
    });
    expectAgrees(name, c.expect);
  });
}
