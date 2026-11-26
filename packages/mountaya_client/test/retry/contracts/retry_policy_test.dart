import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/attempt_budget.dart';
import 'package:test/test.dart';

const _read = OperationDeclaration(
  operationId: 'readThing',
  method: 'GET',
  path: '/v1/things',
  idempotent: true,
);

Object? _keep(Object? json) => json;

void main() {
  test("the standard policy is the contract's, its wait budget among it", () {
    expect(RetryPolicy.standard, const RetryPolicy());
    expect(RetryPolicy.standard.maxRetries, 2);
    expect(RetryPolicy.standard.baseDelay, const Duration(milliseconds: 500));
    expect(RetryPolicy.standard.maxDelay, const Duration(seconds: 30));
    expect(RetryPolicy.standard.waitBudget, const Duration(seconds: 60));
    expect(
      const RetryPolicy(waitBudget: Duration(seconds: 5)),
      isNot(RetryPolicy.standard),
    );
  });

  test('a negative wait budget is refused on the client', () {
    expect(
      () => Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        retry: const RetryPolicy(waitBudget: Duration(seconds: -1)),
      ),
      throwsA(isA<ConfigurationException>()),
    );
  });

  test("a call's wait budget bounds its waits, and a negative one is "
      'refused before any request', () async {
    var sent = 0;
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async {
        sent += 1;
        return http.Response('{"errors":[]}', 503);
      }),
    );
    await expectLater(
      client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        options: const RequestOptions(
          retry: RetryPolicy(
            baseDelay: Duration(seconds: 10),
            waitBudget: Duration.zero,
          ),
        ),
      ),
      throwsA(isA<ServerException>()),
    );
    expect(sent, 1, reason: 'no wait fits a budget of zero');
    await expectLater(
      client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        options: const RequestOptions(
          retry: RetryPolicy(waitBudget: Duration(seconds: -1)),
        ),
      ),
      throwsA(isA<ConfigurationException>()),
    );
    expect(sent, 1);
  });

  test('a call of zero timeout is refused before any request', () async {
    var sent = 0;
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async {
        sent += 1;
        return http.Response('{"data":null}', 200);
      }),
    );
    await expectLater(
      client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        options: const RequestOptions(timeout: Duration.zero),
      ),
      throwsA(isA<ConfigurationException>()),
    );
    expect(sent, 0);
    expect(
      () => Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        timeout: Duration.zero,
      ),
      throwsA(isA<ConfigurationException>()),
    );
    expect(defaultTimeout, const Duration(seconds: 30));
  });
}
