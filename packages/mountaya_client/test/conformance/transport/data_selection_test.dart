import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.data.selection`: the document a Data API call sends for the case's selection, held to
/// the case's tree, read off the request that carried it.
///
/// The first attempt sends the digest alone, so the client is asked to register it, and the
/// document is read off the attempt after. An absent selection sends the operation's full document
/// unchanged (`FULL`). The case names the operation and its input's type, which the document's head
/// prints, and writes the field tree as the model writes one, an array in the tree's order.
void main() {
  conformance('transport.data.selection', (c) {
    final input = c.inputMap;
    final operation = modelDataOperation(
      input['operation'] as String,
      inputType: input['inputType'] as String,
      selection: fieldTree(input['fields'] as List<Object?>),
    );
    final answer = onFakeTime((async) {
      final http = ScriptedClient([
        Answer(
          200,
          body: jsonBody({
            'errors': [
              {'message': 'PersistedQueryNotFound'},
            ],
          }),
        ),
        Answer(
          200,
          body: jsonBody({
            'data': {'directions': <String, Object?>{}},
          }),
        ),
      ]);
      final client = scriptedMountaya(http, credential: withSession);
      final settled = follow(
        async,
        client.query(
          operation,
          input: const {},
          select: input['select'] as Map<String, Object?>?,
          decodeResult: keep,
        ),
      );
      if (settled.error case final MountayaException error) {
        expect(
          http.sent,
          isEmpty,
          reason: 'a refused selection sent a request',
        );
        return {'refused': error.name};
      }
      if (settled.error case final error?) fail('the call raised $error');
      final document =
          ((http.sent.last.json as Map<String, Object?>)['query'] as String);
      return document == operation.document ? 'FULL' : document;
    });
    expectAgrees(answer, c.expect);
  });
}
