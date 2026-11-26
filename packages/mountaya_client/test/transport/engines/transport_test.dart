import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/decode_json_body.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_client/src/retry/rules/attempt_budget.dart';
import 'package:mountaya_client/src/generated/package_version.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/transport/contracts/transport_configuration.dart';
import 'package:mountaya_client/src/transport/engines/transport.dart';
import 'package:mountaya_tool/transport_testing.dart' as scripted;
import 'package:test/test.dart';

import '../../conformance/transport/streams.dart' as streams;

const _read = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'readThing',
  method: 'GET',
  path: '/v1/things/{thing_id}',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

const _write = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'writeThing',
  method: 'POST',
  path: '/v1/things',
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

/// A write that declares an `Idempotency-Key` and an `If-Match`, as the writes to a tagged resource
/// do, so a request that never arrived is repeated.
const _conditionalWrite = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'patchThing',
  method: 'PATCH',
  path: '/v1/things/t1',
  timeout: Duration(seconds: 30),
  declaresIdempotencyKey: true,
  isConditional: true,
);

/// A stream opened by its declaration.
const _thingEvents = OperationDeclaration(
  operationId: 'getThingEvents',
  method: 'GET',
  path: '/v1/things/events',
  success: SuccessKind.eventStream,
);

const _geocode = DataOperation(
  name: 'geocode',
  inputType: 'GeocodeInput!',
  resultType: 'GeocodeResult',
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(requiresSession: true),
  document:
      r'query Geocode($input: GeocodeInput!) { geocode(input: $input) { places { name } } }',
  selection: {
    'places': {'name': true},
  },
);

Object? _keep(Object? json) => json;

Object? _firstOfList(Object? json) => (json as List<Object?>).first;

http.Response _ok([Object? data]) => http.Response(
  jsonEncode({'data': data}),
  200,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('a redirect', () {
    test(
      'is never followed, and no credential reaches the host it names',
      () async {
        final elsewhere = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        final reached = <HttpHeaders>[];
        final answeringElsewhere = elsewhere.listen((request) {
          reached.add(request.headers);
          request.response
            ..statusCode = 200
            ..write('{"data":null}');
          unawaited(request.response.close());
        });
        addTearDown(() => elsewhere.close(force: true));
        addTearDown(answeringElsewhere.cancel);
        final api = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final answeringApi = api.listen((request) {
          request.response
            ..statusCode = 302
            ..headers.set(
              'Location',
              'http://127.0.0.1:${elsewhere.port}/stolen',
            );
          unawaited(request.response.close());
        });
        addTearDown(() => api.close(force: true));
        addTearDown(answeringApi.cancel);
        final client = Mountaya(
          credential: Credential.publishable(
            key: 'pk_test_abc',
            sessionToken: const SessionToken.value('sess_abc'),
          ),
          baseUrls: BaseUrls(rest: Uri.parse('http://127.0.0.1:${api.port}')),
          retry: const RetryPolicy(maxRetries: 0),
        );
        addTearDown(client.close);
        await expectLater(
          client.send(
            _read,
            decodeData: _keep,
            decodeMetadata: _keep,
            pathParameters: const {'thing_id': 't1'},
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.status, 'status', 302)
                .having((error) => error.name, 'name', 'ApiError'),
          ),
        );
        expect(reached, isEmpty);
      },
    );

    test('is asked for with followRedirects off on every request', () async {
      final requests = <http.BaseRequest>[];
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((request) async {
          requests.add(request);
          return _ok();
        }),
      );
      await client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      expect(requests.single.followRedirects, isFalse);
    });
  });

  group('an answer', () {
    test('reads its headers by name in any letter case', () async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient(
          (request) async => http.Response(
            jsonEncode({'data': null}),
            200,
            headers: {
              'content-type': 'application/json',
              'x-request-id': 'req_9',
              'x-mountaya-trace': 'abc',
            },
          ),
        ),
      );
      final response = await client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      expect(response.header('X-Request-Id'), 'req_9');
      expect(response.header('X-MOUNTAYA-TRACE'), 'abc');
      expect(response.header('Retry-After'), isNull);
    });
  });

  group('a request', () {
    final requests = <http.Request>[];

    Mountaya client({String? language, void Function(ResponseReport)? hook}) {
      requests.clear();
      return Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        language: language,
        onResponse: hook,
        httpClient: MockClient((request) async {
          requests.add(request);
          return _ok({'id': 't1'});
        }),
      );
    }

    test(
      'asks for no language in particular where the client names none',
      () async {
        await client().send(
          _read,
          decodeData: _keep,
          decodeMetadata: _keep,
          pathParameters: const {'thing_id': 't1'},
        );
        expect(requests.single.headers['Accept-Language'], '*');
      },
    );

    test("carries the client's language", () async {
      await client(language: 'fr').send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      expect(requests.single.headers['Accept-Language'], 'fr');
    });

    test('writes a path parameter as one segment', () async {
      await client().send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 'a/b c'},
        query: const {
          'sort': '-name',
          'tags': ['a', 'b'],
          'none': null,
        },
      );
      expect(
        requests.single.url.toString(),
        'https://api.mountaya.com/v1/things/a%2Fb%20c?sort=-name&tags=a&tags=b',
      );
    });

    test('refuses a header the client writes itself', () async {
      await expectLater(
        client().send(
          _read,
          decodeData: _keep,
          decodeMetadata: _keep,
          pathParameters: const {'thing_id': 't1'},
          headers: const {'x-api-key': 'pk_other'},
        ),
        throwsA(isA<ConfigurationException>()),
      );
      expect(requests, isEmpty);
    });

    test("carries the caller's own Accept on a buffered call", () async {
      await client().send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
        headers: const {'accept': 'application/geo+json'},
      );
      expect(requests.single.headers['Accept'], 'application/geo+json');
    });

    test('answers whatever the hook throws, now or later', () async {
      final mountaya = client(
        hook: (report) {
          Future<void>.error(StateError('later')).ignore();
          scheduleMicrotask(() => throw StateError('in a microtask'));
          throw StateError('now');
        },
      );
      final response = await mountaya.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      expect(response.data, {'id': 't1'});
    });
  });

  group('every request names the SDK that made it', () {
    const identity = 'mountaya-dart/$packageVersion';
    final requests = <http.BaseRequest>[];

    Mountaya client() {
      requests.clear();
      return Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: const SessionToken.value('sess_abc'),
        ),
        httpClient: MockClient.streaming((request, body) async {
          requests.add(request);
          final text = switch (request.url.path) {
            '/graphql' => '{"data":{"geocode":{"places":[]}}}',
            final path when path.endsWith('/events') =>
              'event: done\nid: 1-0\ndata: {"reason":"completed"}\n\n',
            '/v1/things' => jsonEncode({
              'data': ['a'],
              'extensions': {
                'metadata': {
                  'pagination': {'limit': 50, 'next_cursor': null},
                },
              },
            }),
            _ => '{"data":null}',
          };
          return http.StreamedResponse(
            Stream.value(utf8.encode(text)),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
    }

    test('in X-Mountaya-Client, the packages\' own version', () {
      expect(clientIdentityHeader, 'X-Mountaya-Client');
      expect(clientIdentity, identity);
    });

    test('on a call, and on one that takes no credential', () async {
      final mountaya = client();
      await mountaya.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      await mountaya.send(
        const OperationDeclaration(
          operationId: 'lookUpThing',
          method: 'POST',
          path: '/v1/things/lookup',
          credentials: CredentialDeclaration(takesNoCredential: true),
        ),
        decodeData: _keep,
        decodeMetadata: _keep,
      );
      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.headers['X-Mountaya-Client'], identity);
      }
      expect(requests.last.headers.containsKey('X-API-Key'), isFalse);
    });

    test('on a file, a walk and a Data API call', () async {
      final mountaya = client();
      await mountaya.studio.itineraries.getItineraryExport(
        itinerary_id: 'it',
        query: const rest_schema.GetItineraryExportQuery(
          format: rest_schema.ExportFormat.gpx,
        ),
      );
      await mountaya
          .walk(
            const OperationDeclaration(
              operationId: 'listThings',
              method: 'GET',
              path: '/v1/things',
              idempotent: true,
            ),
            decodeRow: _keep,
          )
          .toList();
      await mountaya.data.geocode(
        input: data_schema.GeocodeInput(query: 'Chamonix'),
      );
      expect(requests, hasLength(3));
      for (final request in requests) {
        expect(
          request.headers['X-Mountaya-Client'],
          identity,
          reason: request.url.path,
        );
      }
    });

    test("on an event stream's open", () async {
      final mountaya = client();
      await mountaya.agent.runs.getAgentRunEvents(run_id: 'ru').toList();
      expect(requests.single.headers['X-Mountaya-Client'], identity);
      expect(requests.single.headers['Accept'], 'text/event-stream');
    });

    test('and refuses a caller header of its name, in any case', () async {
      final mountaya = client();
      await expectLater(
        mountaya.send(
          _read,
          decodeData: _keep,
          decodeMetadata: _keep,
          pathParameters: const {'thing_id': 't1'},
          headers: const {'x-mountaya-client': 'mountaya-dart/9.9.9'},
        ),
        throwsA(isA<ConfigurationException>()),
      );
      expect(requests, isEmpty);
    });
  });

  // An open asks for `text/event-stream`, and nothing of the caller's replaces it: `events` takes no
  // header of the caller's, as Swift's and Kotlin's take none, and the transport refuses an
  // `Accept` handed to a stream's open in any case, as it refuses `X-Mountaya-Client`, before any
  // open.
  group("an event stream's Accept is the client's", () {
    test('on an open by its declaration', () async {
      final requests = <http.BaseRequest>[];
      final client = Mountaya(
        credential: scripted.withSession,
        httpClient: MockClient.streaming((request, body) async {
          requests.add(request);
          return http.StreamedResponse(
            Stream.value(utf8.encode('id: 1\ndata: a\n\n')),
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }),
      );
      await client.events(_thingEvents).first;
      expect(requests.single.headers['Accept'], 'text/event-stream');
      await client.close();
    });

    test('and one handed to the open is refused, in any case', () {
      final transport = Transport(
        configuration: TransportConfiguration(
          credential: scripted.withSession,
          language: null,
          baseUrls: BaseUrls.standard,
          retry: RetryPolicy.standard,
          timeout: defaultTimeout,
          onResponse: null,
          decodeOffIsolateAbove: 1 << 20,
        ),
        httpClient: MockClient((_) async => fail('no request is made')),
        random: scripted.ScriptedRandom(),
      );
      for (final headers in const [
        {'Accept': 'application/json'},
        {'accept': 'text/event-stream'},
        {'ACCEPT': '*/*'},
      ]) {
        expect(
          () => transport.prepare(
            _thingEvents,
            headers: headers,
            accept: 'text/event-stream',
          ),
          throwsA(isA<ConfigurationException>()),
          reason: '$headers',
        );
      }
      final open = transport.prepare(
        _thingEvents,
        headers: const {'X-Trace': 't1'},
        accept: 'text/event-stream',
      );
      expect(open.headers, {'Accept': 'text/event-stream', 'X-Trace': 't1'});
    });
  });

  // `dart:io` throws as it writes a header holding a character past U+007F, an `IOClient` lets that
  // through, and a request that failed so would be read as one that never arrived and repeated. A
  // value no client carries is refused before any request instead, and never repeated.
  group('a header value past ASCII', () {
    /// What each of [calls] raised, made through `dart:io`'s own client to a server on the loopback
    /// that no request reaches, by a client holding [credential] that repeats a request twice.
    Future<List<Object?>> raised(
      List<Future<Object?> Function(Mountaya client)> calls, {
      Credential? credential,
    }) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      var reached = 0;
      final answering = server.listen((request) {
        reached += 1;
        request.response
          ..statusCode = 200
          ..write('{"data":null}');
        unawaited(request.response.close());
      });
      final client = Mountaya(
        credential: credential ?? Credential.publishable(key: 'pk_test_abc'),
        baseUrls: BaseUrls(rest: Uri.parse('http://127.0.0.1:${server.port}')),
        retry: scripted.twoQuickRetries,
      );
      try {
        return [
          for (final call in calls)
            await call(
              client,
            ).then<Object?>((_) => null, onError: (Object error) => error),
        ];
      } finally {
        await client.close();
        await answering.cancel();
        await server.close(force: true);
        expect(reached, 0);
      }
    }

    test(
      'in an If-Match, an Idempotency-Key or a header of the caller is refused before any request',
      () async {
        expect(
          await raised([
            (client) => client.send(
              _conditionalWrite,
              decodeData: _keep,
              decodeMetadata: _keep,
              ifMatch: '"café"',
            ),
            (client) => client.send(
              _conditionalWrite,
              decodeData: _keep,
              decodeMetadata: _keep,
              idempotencyKey: 'clé-1',
            ),
            (client) => client.send(
              _conditionalWrite,
              decodeData: _keep,
              decodeMetadata: _keep,
              headers: const {'X-Trip': 'Croix-de-Fer, étape 3'},
            ),
          ]),
          everyElement(isA<ConfigurationException>()),
        );
      },
    );

    test(
      'in a session token read per request is refused at the read',
      () async {
        expect(
          await raised(
            [
              (client) => client.send(
                _read,
                decodeData: _keep,
                decodeMetadata: _keep,
                pathParameters: const {'thing_id': 't1'},
              ),
            ],
            credential: Credential.publishable(
              key: 'pk_test_abc',
              sessionToken: SessionToken.function(() => 'sess_tést'),
            ),
          ),
          [isA<ConfigurationException>()],
        );
      },
    );

    test("in a visitor's Cookie is refused at the read", () async {
      expect(
        await raised(
          [
            (client) => client.send(
              const OperationDeclaration(
                operationId: 'readSharedThing',
                method: 'GET',
                path: '/v1/shared/things',
                idempotent: true,
                credentials: CredentialDeclaration(acceptsShareToken: true),
              ),
              decodeData: _keep,
              decodeMetadata: _keep,
            ),
          ],
          credential: Credential.share(
            token: 'share_abc',
            cookies: (_) => 'visitor=Zoé',
          ),
        ),
        [isA<ConfigurationException>()],
      );
    });

    test('in a credential or a language is refused as the client is made', () {
      expect(
        () => Credential.publishable(key: 'pk_tést'),
        throwsA(isA<ConfigurationException>()),
      );
      expect(
        () => Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          language: 'fr-Ç',
        ),
        throwsA(isA<ConfigurationException>()),
      );
    });

    test(
      "in the id a stream resumes from ends the stream before the reopen",
      () {
        fakeAsync((async) {
          final http = scripted.ScriptedClient([
            scripted.Streamed(
              200,
              chunks: [
                (
                  Duration.zero,
                  utf8.encode('id: é-1\ndata: a\n\nid: é-2\ndata: b\n\n'),
                ),
              ],
              end: const scripted.Closes(),
            ),
          ]);
          final client = scripted.scriptedMountaya(
            http,
            credential: scripted.withSession,
          );
          final errors = <Object>[];
          var done = false;
          final listening = client
              .events(_thingEvents)
              .listen((_) {}, onError: errors.add, onDone: () => done = true);
          async.elapse(const Duration(minutes: 1));
          expect(errors, [isA<ConfigurationException>()]);
          expect(done, isTrue);
          expect(http.sent, hasLength(1));
          unawaited(listening.cancel());
        });
      },
    );
  });

  group('a body', () {
    test(
      'that does not decode is the base ApiException, carrying the failure',
      () async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient(
            (request) async =>
                http.Response('not json', 200, headers: {'x-request-id': 'r1'}),
          ),
        );
        await expectLater(
          client.send(
            _read,
            decodeData: _keep,
            decodeMetadata: _keep,
            pathParameters: const {'thing_id': 't1'},
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.name, 'name', 'ApiError')
                .having((error) => error.requestId, 'requestId', 'r1')
                .having(
                  (error) => error.cause,
                  'cause',
                  isA<FormatException>(),
                ),
          ),
        );
      },
    );

    test('above the threshold is decoded off the calling isolate', () async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        decodeOffIsolateAbove: 0,
        httpClient: MockClient((request) async => _ok({'big': true})),
      );
      final response = await client.send(
        _read,
        decodeData: (json) => (json as Map<String, Object?>)['big'],
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
      );
      expect(response.data, isTrue);
    });

    test(
      'above the threshold decodes from many chunks as it does below it',
      () async {
        final data = {
          'name': 'Col du Galibier — étape 3, 🚴',
          'points': [
            for (var i = 0; i < 100; i++) [6.4 + i / 1000, 45.06],
          ],
        };
        final bytes = utf8.encode(jsonEncode({'data': data}));
        Future<Object?> read(int threshold) async {
          final client = Mountaya(
            credential: Credential.publishable(key: 'pk_test_abc'),
            decodeOffIsolateAbove: threshold,
            // Five bytes a chunk, so a character outside ASCII is split between two.
            httpClient: MockClient.streaming(
              (request, body) async => http.StreamedResponse(
                Stream.fromIterable([
                  for (var start = 0; start < bytes.length; start += 5)
                    bytes.sublist(start, min(start + 5, bytes.length)),
                ]),
                200,
              ),
            ),
          );
          final response = await client.send(
            _read,
            decodeData: _keep,
            decodeMetadata: _keep,
            pathParameters: const {'thing_id': 't1'},
          );
          return response.data;
        }

        expect(await read(0), data);
        expect(await read(bytes.length), data);
      },
    );

    test(
      'above the threshold that does not decode is the base ApiException, carrying the failure',
      () async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          decodeOffIsolateAbove: 0,
          httpClient: MockClient(
            (request) async =>
                http.Response('not json', 200, headers: {'x-request-id': 'r1'}),
          ),
        );
        await expectLater(
          client.send(
            _read,
            decodeData: _keep,
            decodeMetadata: _keep,
            pathParameters: const {'thing_id': 't1'},
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.name, 'name', 'ApiError')
                .having((error) => error.requestId, 'requestId', 'r1')
                .having(
                  (error) => error.cause,
                  'cause',
                  isA<FormatException>(),
                ),
          ),
        );
      },
    );

    test(
      'above the threshold whose decoder throws is the base ApiException, carrying what it threw',
      () async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          decodeOffIsolateAbove: 0,
          httpClient: MockClient((request) async => _ok({'not': 'a list'})),
        );
        await expectLater(
          client.send(
            _read,
            decodeData: _firstOfList,
            decodeMetadata: _keep,
            pathParameters: const {'thing_id': 't1'},
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.name, 'name', 'ApiError')
                .having((error) => error.cause, 'cause', isA<TypeError>()),
          ),
        );
      },
    );

    test(
      'of JSON is sent as the bytes its text has in UTF-8, outside ASCII included',
      () async {
        final requests = <http.Request>[];
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((request) async {
            requests.add(request);
            return _ok();
          }),
        );
        const json = {
          'name': 'Refuge du Goûter → 🏔️, 山小屋',
          'ascent': 1234.5,
          'tags': ['été', null],
        };
        await client.send(
          _write,
          decodeData: _keep,
          decodeMetadata: _keep,
          body: const JsonBody(json),
        );
        expect(requests.single.bodyBytes, utf8.encode(jsonEncode(json)));
        expect(requests.single.headers['Content-Type'], 'application/json');
      },
    );

    test('of a form is written as multipart parts', () async {
      final requests = <http.Request>[];
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((request) async {
          requests.add(request);
          return _ok();
        }),
      );
      await client.send(
        const OperationDeclaration(
          surface: Surface.rest,
          operationId: 'postForm',
          method: 'POST',
          path: '/v1/forms',
          idempotent: true,
          timeout: Duration(seconds: 30),
          credentials: CredentialDeclaration(
            actingUser: ActingUser.none,
            acceptsShareToken: false,
            requiresSession: false,
            requiresSecretKey: false,
            takesNoCredential: false,
            pendingInvitee: false,
          ),
        ),
        decodeData: _keep,
        decodeMetadata: _keep,
        body: MultipartBody(
          fields: const {'name': 'Tour'},
          files: {
            'file': MultipartFile(
              bytes: utf8.encode('<gpx/>'),
              filename: 'tour.gpx',
              contentType: 'application/gpx+xml',
            ),
          },
        ),
      );
      final request = requests.single;
      expect(
        request.headers['Content-Type'],
        'multipart/form-data; boundary=MountayaFormBoundary7Hq2Xw',
      );
      expect(
        request.body,
        '--MountayaFormBoundary7Hq2Xw\r\n'
        'Content-Disposition: form-data; name="name"\r\n\r\nTour\r\n'
        '--MountayaFormBoundary7Hq2Xw\r\n'
        'Content-Disposition: form-data; name="file"; filename="tour.gpx"\r\n'
        'Content-Type: application/gpx+xml\r\n\r\n<gpx/>\r\n'
        '--MountayaFormBoundary7Hq2Xw--\r\n',
      );
    });

    // A call by its declaration hands the transport a part's media type as its caller wrote it.
    test(
      "of a form refuses a part's media type that would write a header or a part of its own, "
      'before any request',
      () async {
        final requests = <http.BaseRequest>[];
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((request) async {
            requests.add(request);
            return _ok();
          }),
        );
        for (final type in [
          'application/gpx+xml\r\nX-Injected: 1',
          'application/gpx+xml\n\nnot the file',
          'application/gpx+xml\r\n\r\n\r\n--MountayaFormBoundary7Hq2Xw\r\n'
              'Content-Disposition: form-data; name="other"\r\n\r\nsmuggled',
        ]) {
          await expectLater(
            client.send(
              const OperationDeclaration(
                operationId: 'postForm',
                method: 'POST',
                path: '/v1/forms',
                idempotent: true,
              ),
              decodeData: _keep,
              decodeMetadata: _keep,
              body: MultipartBody(
                files: {
                  'file': MultipartFile(
                    bytes: utf8.encode('<gpx/>'),
                    filename: 'tour.gpx',
                    contentType: type,
                  ),
                },
              ),
            ),
            throwsA(isA<ConfigurationException>()),
            reason: type,
          );
        }
        expect(requests, isEmpty);
      },
    );
  });

  // Each body is decoded once, a success's refusal read from the envelope that decode answers, so
  // every case runs with the answer decoded on the calling isolate and with it decoded off it.
  group('a Data API answer', () {
    final sent = <Map<String, Object?>>[];
    const places = {
      'places': [
        {'name': 'Chamonix-Mont-Blanc'},
      ],
    };

    http.Response answer(Object? body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

    Mountaya client(
      List<http.Response> answers, {
      int decodeOffIsolateAbove = defaultDecodeOffIsolateAbove,
    }) {
      sent.clear();
      final script = [...answers];
      return Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: const SessionToken.value('sess_abc'),
        ),
        retry: const RetryPolicy(maxRetries: 0),
        decodeOffIsolateAbove: decodeOffIsolateAbove,
        httpClient: MockClient((request) async {
          sent.add(
            jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, Object?>,
          );
          return script.removeAt(0);
        }),
      );
    }

    Future<Object?> geocode(Mountaya mountaya) => mountaya.query(
      _geocode,
      input: const {'query': 'Chamonix'},
      decodeResult: _keep,
    );

    for (final (where, threshold) in [
      ('decoded on the calling isolate', defaultDecodeOffIsolateAbove),
      ('decoded off it', 0),
    ]) {
      test(
        'asking for the document, is sent again with it before its data is read, $where',
        () async {
          final mountaya = client([
            answer({
              'errors': [
                {'message': 'PersistedQueryNotFound'},
              ],
              'data': 'no object',
            }),
            answer({
              'data': {'geocode': places},
            }),
          ], decodeOffIsolateAbove: threshold);
          expect(await geocode(mountaya), places);
          expect(sent, hasLength(2));
          expect(sent.first.containsKey('query'), isFalse);
          expect(sent.last['query'], _geocode.document);
          expect(sent.last['extensions'], sent.first['extensions']);
        },
      );

      test(
        'declining the protocol, is sent again with the document alone, as every next call is, $where',
        () async {
          final mountaya = client([
            answer({
              'errors': [
                {'message': 'PersistedQueryNotSupported'},
              ],
              'data': null,
            }),
            answer({
              'data': {'geocode': places},
            }),
            answer({
              'data': {'geocode': places},
            }),
          ], decodeOffIsolateAbove: threshold);
          expect(await geocode(mountaya), places);
          expect(await geocode(mountaya), places);
          expect(
            [for (final body in sent) body.containsKey('query')],
            [false, true, true],
          );
          expect(
            [for (final body in sent) body.containsKey('extensions')],
            [true, false, false],
          );
        },
      );

      test(
        'whose data is no object, beside no refusal, is the base ApiException, $where',
        () async {
          final mountaya = client([
            answer({
              'errors': [
                {'message': 'boom'},
              ],
              'data': 'no object',
            }),
          ], decodeOffIsolateAbove: threshold);
          await expectLater(
            geocode(mountaya),
            throwsA(
              isA<ApiException>()
                  .having((error) => error.name, 'name', 'ApiError')
                  .having(
                    (error) => error.cause,
                    'cause',
                    isA<FormatException>(),
                  ),
            ),
          );
        },
      );

      test(
        'carrying an ordinary error is a DataException carrying it, $where',
        () async {
          final mountaya = client([
            answer({
              'errors': [
                {
                  'message': 'Bad input',
                  'extensions': {'code': 'BAD_USER_INPUT'},
                },
              ],
              'data': {'geocode': null},
            }),
          ], decodeOffIsolateAbove: threshold);
          await expectLater(
            geocode(mountaya),
            throwsA(
              isA<DataException>()
                  .having((error) => error.code, 'code', 'BAD_USER_INPUT')
                  .having(
                    (error) => error.errors.single.message,
                    'message',
                    'Bad input',
                  ),
            ),
          );
        },
      );

      test('without its field is a DataException, $where', () async {
        final mountaya = client([
          answer({'data': <String, Object?>{}}),
        ], decodeOffIsolateAbove: threshold);
        await expectLater(geocode(mountaya), throwsA(isA<DataException>()));
      });
    }

    test(
      'that fails, asking for the document, is sent again with it',
      () async {
        final mountaya = client([
          answer({
            'errors': [
              {
                'message': 'missing',
                'extensions': {'code': 'PERSISTED_QUERY_NOT_FOUND'},
              },
            ],
          }, 400),
          answer({
            'data': {'geocode': places},
          }),
        ]);
        expect(await geocode(mountaya), places);
        expect(sent.last['query'], _geocode.document);
      },
    );

    test('that fails otherwise is the error its status maps to', () async {
      final mountaya = client([
        answer({
          'errors': [
            {
              'message': 'nope',
              'extensions': {'code': 'FORBIDDEN'},
            },
          ],
        }, 403),
      ]);
      await expectLater(
        geocode(mountaya),
        throwsA(
          isA<ApiException>()
              .having((error) => error.status, 'status', 403)
              .having((error) => error.code, 'code', 'FORBIDDEN'),
        ),
      );
      expect(sent, hasLength(1));
    });
  });

  test(
    'an abort during a request settles with its reason, never a ConnectionException',
    () async {
      final signal = AbortSignal();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((request) => Completer<http.Response>().future),
      );
      final call = client.send(
        _read,
        decodeData: _keep,
        decodeMetadata: _keep,
        pathParameters: const {'thing_id': 't1'},
        options: RequestOptions(signal: signal),
      );
      const reason = 'the caller left';
      signal.abort(reason);
      await expectLater(call, throwsA(reason));
    },
  );

  // `CONTRACT-GAPS.md`, `transport.errors.retry-after`: how an HTTP date, which names an instant,
  // is carried in whole seconds.
  test(
    "a Retry-After date's distance is carried in whole seconds, rounded up",
    () {
      fakeAsync((async) {
        final client = scripted.scriptedMountaya(
          scripted.ScriptedClient([
            scripted.Answer(
              429,
              headers: const {'Retry-After': 'Thu, 01 Jan 2026 00:00:02 GMT'},
              body: scripted.errorBody('TOO_MANY_REQUESTS'),
            ),
          ]),
          retry: scripted.noRetries,
        );
        final error = scripted
            .follow(
              async,
              client.send(
                scripted.aRead,
                decodeData: _keep,
                decodeMetadata: _keep,
              ),
            )
            .error;
        expect(
          error,
          isA<RateLimitException>().having(
            (error) => error.retryAfter,
            'retryAfter',
            const Duration(seconds: 2),
          ),
        );
      }, initialTime: DateTime.utc(2026, 1, 1, 0, 0, 0, 200));
    },
  );

  // `CONTRACT-GAPS.md`, `transport.errors.retry-after`: a count of seconds longer than a `Duration`
  // holds is a wait no budget fits, as it is in both native SDKs, never one wrapped into another.
  test('a Retry-After longer than a Duration holds settles at once, its wait '
      'the longest one holds', () {
    fakeAsync((async) {
      final http = scripted.ScriptedClient([
        scripted.Answer(
          429,
          headers: const {'Retry-After': '10000000000000'},
          body: scripted.errorBody('TOO_MANY_REQUESTS'),
        ),
        scripted.Answer(200, body: scripted.emptySuccess),
      ]);
      final client = scripted.scriptedMountaya(http);
      final settled = scripted.follow(
        async,
        client.send(scripted.aRead, decodeData: _keep, decodeMetadata: _keep),
      );
      expect(
        settled.error,
        isA<RateLimitException>().having(
          (error) => error.retryAfter,
          'retryAfter',
          const Duration(seconds: 9223372036854),
        ),
      );
      expect(http.sent, hasLength(1));
    });
  });

  // `CONTRACT-GAPS.md`, `transport.events.reconnect`: a stream is read by the union its events are,
  // as both native SDKs read it, so a stream of the collaboration union this build names no
  // operation of, one a later contract adds, is a list stream rather than a feed of no vocabulary.
  test('a stream of the collaboration union a later contract adds is read as a '
      'list stream', () {
    fakeAsync((async) {
      const later = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'getCollectionEvents',
        method: 'GET',
        path: '/v1/collections/{collection_id}/events',
        idempotent: true,
        credentials: scripted.noCredentialFacts,
        success: SuccessKind.eventStream,
      );
      final http = scripted.ScriptedClient([
        scripted.Streamed(
          200,
          chunks: [
            (
              Duration.zero,
              utf8.encode(
                streams.record(const {
                      'event': 'presence.join',
                      'id': '5-0',
                      'userId': 'usr_1',
                    }) +
                    streams.sse(
                      event: 'a-member-a-later-tag-adds',
                      id: '6-0',
                      data: '{}',
                    ),
              ),
            ),
          ],
          end: const scripted.Closes(),
        ),
        const scripted.Never(),
      ]);
      final transport = Transport(
        configuration: TransportConfiguration(
          credential: scripted.withSession,
          language: null,
          baseUrls: BaseUrls.standard,
          retry: RetryPolicy.standard,
          timeout: defaultTimeout,
          onResponse: null,
          decodeOffIsolateAbove: 1 << 20,
        ),
        httpClient: http,
        random: scripted.ScriptedRandom(),
      );
      final frames = <rest_schema.CollabStreamEvent>[];
      final subscription = transport
          .events(
            later,
            decodeEvent: rest_schema.CollabStreamEvent.fromJson,
            pathParameters: const {'collection_id': 'co'},
          )
          .listen((frame) => frames.add(frame.event));
      async.elapse(const Duration(minutes: 5));

      expect(frames, [isA<rest_schema.CollabPresenceJoinEvent>()]);
      expect(http.sent.length, greaterThan(1));
      expect(
        [
          for (final reopen in http.sent.skip(1))
            reopen.header('Last-Event-ID'),
        ],
        everyElement(isNull),
        reason: 'a live frame\'s id moves no position',
      );
      unawaited(subscription.cancel());
    });
  });

  // `CONTRACT-GAPS.md`, `transport.errors.idempotency-key`: an error raised before an attempt is
  // answered carries the key, fixed before the first attempt.
  group('an error a keyed write raises before any answer carries its key', () {
    const write = OperationDeclaration(
      surface: Surface.rest,
      operationId: 'writeThing',
      method: 'POST',
      path: '/v1/things',
      timeout: Duration(seconds: 30),
      credentials: scripted.noCredentialFacts,
      declaresIdempotencyKey: true,
    );
    const drawn = '7f3a0c1e-5b2d-4a6f-8e91-000000000001';

    Object? raised(SessionToken token) {
      Object? error;
      fakeAsync((async) {
        final http = scripted.ScriptedClient(const []);
        final client = scripted.scriptedMountaya(
          http,
          credential: Credential.publishable(
            key: 'pk_test_abc',
            sessionToken: token,
          ),
          retry: scripted.noRetries,
        );
        error = scripted
            .follow(
              async,
              client.send(write, decodeData: _keep, decodeMetadata: _keep),
            )
            .error;
        expect(http.sent, isEmpty);
      });
      return error;
    }

    test('where its credential is refused at the first attempt', () {
      expect(
        raised(SessionToken.function(() => 'not_a_session_token')),
        isA<ConfigurationException>().having(
          (error) => error.idempotencyKey,
          'idempotencyKey',
          drawn,
        ),
      );
    });

    test('where the budget ends the wait for a first token', () {
      expect(
        raised(SessionToken.source(_MintingForever())),
        isA<ConnectionException>().having(
          (error) => error.idempotencyKey,
          'idempotencyKey',
          drawn,
        ),
      );
    });
  });

  // `CONTRACT-GAPS.md`, `transport.browser.cookie-mode`: under a share token that asks for the
  // visitor's cookies, an operation declaring no share token is told a read or a write by its
  // method, never by what else it declares.
  test('a read is told from a write by its method alone', () async {
    final requests = <http.BaseRequest>[];
    final client = Mountaya(
      credential: Credential.share(
        token: 'share_abc',
        cookies: (_) => 'visitor=7',
      ),
      httpClient: MockClient((request) async {
        requests.add(request);
        return _ok();
      }),
    );
    await client.send(
      const OperationDeclaration(
        surface: Surface.rest,
        operationId: 'headThing',
        method: 'HEAD',
        path: '/v1/things',
        credentials: scripted.noCredentialFacts,
      ),
      decodeData: _keep,
      decodeMetadata: _keep,
    );
    expect(requests.single.headers['Cookie'], 'visitor=7');
    expect(requests.single.headers.containsKey('X-Share-Token'), isFalse);
    await expectLater(
      client.send(
        const OperationDeclaration(
          surface: Surface.rest,
          operationId: 'searchThings',
          method: 'POST',
          path: '/v1/things/search',
          idempotent: true,
          credentials: scripted.noCredentialFacts,
        ),
        decodeData: _keep,
        decodeMetadata: _keep,
      ),
      throwsA(isA<ConfigurationException>()),
    );
    expect(requests, hasLength(1));
  });

  // `transport.credentials`: under a share token that asks for the visitor's cookies, a read is
  // one sent with `GET`, `HEAD` or `OPTIONS` in any letter case, and goes out on the visitor's
  // session even where its operation requires a session token, which the server judges.
  test('a read in any letter case goes out on the visitor\'s session, one '
      'requiring a session token included', () async {
    final requests = <http.BaseRequest>[];
    final client = Mountaya(
      credential: Credential.share(
        token: 'share_abc',
        cookies: (_) => 'visitor=7',
      ),
      httpClient: MockClient((request) async {
        requests.add(request);
        return _ok();
      }),
    );
    for (final method in ['get', 'Options', 'GET']) {
      await client.send(
        OperationDeclaration(
          surface: Surface.rest,
          operationId: 'readThing',
          method: method,
          path: '/v1/things',
          credentials: const CredentialDeclaration(requiresSession: true),
        ),
        decodeData: _keep,
        decodeMetadata: _keep,
      );
    }
    expect(requests, hasLength(3));
    for (final request in requests) {
      expect(request.headers['Cookie'], 'visitor=7');
      expect(request.headers.containsKey('X-Share-Token'), isFalse);
      expect(request.headers.containsKey('X-API-Key'), isFalse);
    }
    await expectLater(
      client.send(
        const OperationDeclaration(
          surface: Surface.rest,
          operationId: 'writeThing',
          method: 'post',
          path: '/v1/things',
          credentials: CredentialDeclaration(requiresSession: true),
        ),
        decodeData: _keep,
        decodeMetadata: _keep,
      ),
      throwsA(isA<ConfigurationException>()),
    );
    expect(requests, hasLength(3));
  });

  // `CONTRACT-GAPS.md`, the Data API's operations: the printed facts require a session token and
  // declare nothing else, as `sdk/SPEC.md` section 6 says every Data API request carries one, and
  // every one is a query, a read over its `POST`, which a share token that asks for the visitor's
  // cookies sends on the visitor's session (`sdk/SPEC.md` section 1).
  test('a Data API call requires a session token, and goes out on a visitor\'s '
      'session as a read', () async {
    final requests = <http.BaseRequest>[];
    Future<Object?> geocode(Credential credential) => Mountaya(
      credential: credential,
      httpClient: MockClient((request) async {
        requests.add(request);
        return _ok({
          'geocode': {'places': <Object?>[]},
        });
      }),
    ).query(_geocode, input: const {'query': 'Chamonix'}, decodeResult: _keep);
    for (final credential in [
      Credential.publishable(key: 'pk_test_abc'),
      Credential.share(token: 'share_abc'),
    ]) {
      await expectLater(
        geocode(credential),
        throwsA(isA<ConfigurationException>()),
        reason: '$credential',
      );
    }
    expect(requests, isEmpty);
    await geocode(
      Credential.share(token: 'share_abc', cookies: (_) => 'visitor=7'),
    );
    expect(requests.single.method, 'POST');
    expect(requests.single.headers['Cookie'], 'visitor=7');
    expect(requests.single.headers.containsKey('X-Share-Token'), isFalse);
    expect(requests.single.headers.containsKey('X-API-Key'), isFalse);
    requests.clear();
    await geocode(
      Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ),
    );
    expect(requests.single.headers['X-API-Key'], 'pk_test_abc');
    expect(requests.single.headers['X-Session-Token'], 'sess_abc');
  });
}

/// A session source whose first token is on its way and never arrives.
final class _MintingForever implements SessionTokenSource {
  @override
  SessionSnapshot get snapshot => const SessionSnapshot(isMinting: true);

  @override
  Stream<SessionSnapshot> subscribe() => const Stream.empty();
}
