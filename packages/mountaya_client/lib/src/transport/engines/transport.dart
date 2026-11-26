import 'dart:async';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

import '../../abort/contracts/abort_signal.dart';
import '../../credentials/contracts/credential.dart';
import '../../credentials/contracts/credential_projection.dart';
import '../../credentials/contracts/resolved_session.dart';
import '../../credentials/contracts/session_snapshot.dart';
import '../../credentials/contracts/session_token.dart';
import '../../credentials/rules/is_carried_header_value.dart';
import '../../credentials/rules/is_read_request.dart';
import '../../credentials/rules/project_credential.dart';
import '../../credentials/rules/resolve_session.dart';
import '../../errors/contracts/error_envelope.dart';
import '../../errors/contracts/mountaya_exception.dart';
import '../../errors/rules/read_error_envelope.dart';
import '../../events/contracts/event_stream.dart';
import '../../events/contracts/framed.dart';
import '../../events/contracts/stream_reading.dart';
import '../../events/engines/event_stream_reader.dart';
import '../../generated/api_error_code.dart';
import '../../events/rules/stream_reading_for.dart';
import '../../pagination/engines/cursor_walk.dart';
import '../../pagination/rules/next_cursor_of.dart';
import '../../queries/queries.dart';
import '../../ratelimit/contracts/rate_limit_state.dart';
import '../../ratelimit/rules/read_rate_limit.dart';
import '../../retry/rules/attempt_budget.dart';
import '../../retry/rules/backoff_delay.dart';
import '../../retry/rules/check_retry_policy.dart';
import '../../retry/rules/is_retryable.dart';
import '../../retry/rules/parse_retry_after.dart';
import '../../retry/rules/wait_before_retry.dart';
import '../../seams/contracts/random_source.dart';
import '../../selection/rules/narrow_selection.dart';
import '../../selection/rules/query_document.dart';
import '../contracts/binary_response.dart';
import '../contracts/operation_caller.dart';
import '../contracts/operation_declaration.dart';
import '../contracts/prepared_call.dart';
import '../contracts/request_options.dart';
import '../contracts/response.dart';
import '../contracts/response_report.dart';
import '../contracts/transport_answer.dart';
import '../contracts/transport_configuration.dart';
import '../rules/check_stream_refusal.dart';
import '../rules/client_identity.dart';
import '../rules/conditional_tag_for.dart';
import '../rules/decode_json_body.dart';
import '../rules/encode_json_body.dart';
import '../rules/idempotency_key_for.dart';
import '../rules/request_address.dart';
import '../rules/write_form_body.dart';

/// The header an answer names its request by.
const String requestIdHeader = 'X-Request-Id';

/// The header a reopen sends the position it resumes from in.
const String lastEventIdHeader = 'Last-Event-ID';

/// The path every Data API operation is posted to, the model's `data.endpoint`.
const String dataEndpoint = '/graphql';

/// The version of automatic persisted queries a Data API request names.
const int _persistedQueryVersion = 1;

/// The headers the client writes itself, which no caller's header may name, in lower case.
const Set<String> _clientHeaders = {
  'x-mountaya-client',
  'x-api-key',
  'x-session-token',
  'x-share-token',
  'accept-language',
  'idempotency-key',
  'if-match',
  'last-event-id',
  'cookie',
};

/// The pipeline every operation is sent through (SPEC.md section 4): the credential's headers,
/// the attempt budget, the retries and their waits, the error ladder and the decoding of a success.
///
/// It is the one implementation of [OperationCaller], and it reaches the network through a
/// `package:http` `Client` and nothing else, so a test that substitutes the client, the clock and
/// the random source runs every rule here without a server.
@internal
final class Transport implements OperationCaller {
  /// A transport sending through [httpClient], drawing from [random].
  Transport({
    required this.configuration,
    required this.httpClient,
    required this.random,
  });

  /// What the client was built with.
  final TransportConfiguration configuration;

  /// The client every request is sent through.
  final http.Client httpClient;

  /// Where the jitter and the keys are drawn from.
  final RandomSource random;

  final PersistedQuerySupport _persistedQueries = PersistedQuerySupport();

  @override
  Future<Response<D, M>> call<D, M>(
    OperationDeclaration operation, {
    required D Function(Object? json) decodeData,
    required M Function(Object? json) decodeMetadata,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestBody? body,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  }) => send(
    operation,
    decodeData: decodeData,
    decodeMetadata: decodeMetadata,
    pathParameters: pathParameters,
    query: query,
    body: body,
    idempotencyKey: idempotencyKey,
    ifMatch: ifMatch,
    options: options,
  );

  /// Calls an operation whose success is the JSON envelope, with [headers] of the caller's own.
  Future<Response<D, M>> send<D, M>(
    OperationDeclaration operation, {
    required D Function(Object? json) decodeData,
    required M Function(Object? json) decodeMetadata,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    RequestBody? body,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  }) async {
    final prepared = prepare(
      operation,
      pathParameters: pathParameters,
      query: query,
      headers: headers,
      body: body,
      accept: 'application/json',
      idempotencyKey: idempotencyKey,
      ifMatch: ifMatch,
      options: options,
    );
    return _run(prepared, (answer) async {
      if (!answer.isSuccess) return _Failed(failure(answer, prepared));
      try {
        final (data, metadata) = await decodeJsonBody(
          answer,
          _envelopeReader(decodeData, decodeMetadata),
          offIsolateAbove: configuration.decodeOffIsolateAbove,
        );
        return _Done(
          Response(
            data: data,
            metadata: metadata,
            status: answer.status,
            headers: answer.headers,
            requestId: answer.header(requestIdHeader),
          ),
        );
      } on Object catch (cause, stack) {
        // A `FormatException` or the `TypeError` of a failed read never reaches a caller: the body
        // that does not decode is the base `ApiException`, carrying the decoder's failure.
        return _Failed(undecodable(answer, prepared, cause, stack));
      }
    });
  }

  @override
  Future<BinaryResponse> binary(
    OperationDeclaration operation, {
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestBody? body,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  }) async {
    final prepared = prepare(
      operation,
      pathParameters: pathParameters,
      query: query,
      body: body,
      accept: '*/*',
      idempotencyKey: idempotencyKey,
      ifMatch: ifMatch,
      options: options,
    );
    return _run(prepared, (answer) async {
      if (!answer.isSuccess) return _Failed(failure(answer, prepared));
      return _Done(
        BinaryResponse(
          bytes: answer.body,
          contentType: answer.header('Content-Type') ?? octetStream,
          status: answer.status,
          headers: answer.headers,
          requestId: answer.header(requestIdHeader),
        ),
      );
    });
  }

  @override
  EventStream<E> events<E>(
    OperationDeclaration operation, {
    required E Function(Object? json) decodeEvent,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestOptions? options,
  }) => openEvents(
    operation,
    reading: streamReadingFor(operation.operationId, vocabularyOf<E>(), (
      record,
    ) {
      final data = foldedEventData(record);
      if (data == null) return null;
      try {
        return (decodeEvent(data),);
      } on Object {
        // A record whose data this build cannot read is passed over, its position left where it
        // was, so a reopen has it sent again.
        return null;
      }
    }).unwrapped(),
    pathParameters: pathParameters,
    query: query,
    options: options,
  );

  /// Opens the stream [operation] answers, its records read by [reading], and returns it.
  EventStream<E> openEvents<E>(
    OperationDeclaration operation, {
    required StreamReading<E> reading,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    RequestOptions? options,
    void Function(MountayaException? failure)? observer,
  }) => EventStream<E>(
    (member) => EventStreamReader<E>(
      transport: this,
      prepare: () => prepare(
        operation,
        pathParameters: pathParameters,
        query: query,
        headers: headers,
        accept: eventStreamMediaType,
        options: options,
      ),
      reading: reading,
      member: member,
      observer: observer,
    ).open(),
  );

  @override
  Stream<R> walk<R>(
    OperationDeclaration operation, {
    required R Function(Object? json) decodeRow,
    required int pageSize,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    int? maxPages,
    RequestOptions? options,
  }) {
    final rest = <String, Object?>{...?query};
    final written = rest.remove('cursor');
    rest.remove('limit');
    // A page above the client's threshold is decoded by `Isolate.run`, which sends the reader to
    // another isolate: built from the row decoder alone, it carries nothing of the walk, the
    // transport or the HTTP client, none of which can be sent.
    final readPage = _pageReader(decodeRow);
    return CursorWalk<R>(
      cursor: written?.toString(),
      pageSize: pageSize,
      maxPages: maxPages,
      signal: options?.signal,
      page: (cursor, limit, signal) async {
        final page = await send<List<R>, Object?>(
          operation,
          decodeData: readPage,
          decodeMetadata: _openMetadata,
          pathParameters: pathParameters,
          query: {...rest, 'limit': limit, 'cursor': ?cursor},
          headers: headers,
          options: RequestOptions(
            retry: options?.retry,
            timeout: options?.timeout,
            signal: signal,
          ),
        );
        return (
          rows: page.data,
          nextCursor: nextCursorOf(page.metadata),
          status: page.status,
          requestId: page.requestId,
        );
      },
    ).open();
  }

  @override
  Future<R> data<R>(
    DataOperation operation, {
    required Object? input,
    required R Function(Object? json) decodeResult,
    Map<String, Object?>? select,
    RequestOptions? options,
  }) async {
    final document = select == null
        ? operation.document
        : queryDocument(
            operation.name,
            operation.inputType,
            narrowSelection(operation.selection, select),
          );
    final digest = persistedQueryDigest(document);
    var attempt = _persistedQueries.firstAttempt(digest);
    final declaration = OperationDeclaration(
      surface: Surface.data,
      operationId: operation.name,
      method: 'POST',
      path: dataEndpoint,
      idempotent: true,
      timeout: operation.timeout,
      credentials: _declaredRead(operation.credentials),
    );
    while (true) {
      final sent = attempt;
      final prepared = prepare(
        declaration,
        body: JsonBody({
          if (sent.sendsDocument) 'query': document,
          'variables': {'input': input},
          if (sent.digest case final hash?)
            'extensions': {
              'persistedQuery': {
                'version': _persistedQueryVersion,
                'sha256Hash': hash,
              },
            },
        }),
        accept: 'application/json',
        options: options,
      );
      final outcome = await _run(
        prepared,
        (answer) => _readData(answer, prepared, operation, sent, decodeResult),
      );
      switch (outcome) {
        case _DataAnswered<R>(:final result):
          return result;
        case _DataResend<R>(:final next):
          attempt = next;
      }
    }
  }

  Future<_Settled<_DataOutcome<R>>> _readData<R>(
    TransportAnswer answer,
    PreparedCall call,
    DataOperation operation,
    PersistedQueryAttempt attempt,
    R Function(Object? json) decodeResult,
  ) async {
    // A digest-only request's refusal is read before the rule that a success carrying errors is a
    // failure, since the ordinary answer to a digest the server does not hold yet is one. Each body
    // is decoded once: a failing answer for its errors here, and a success off the calling isolate
    // where it is large, its refusal read from the envelope that one decode answers.
    if (!answer.isSuccess) {
      final envelope = readErrorEnvelope(answer.body);
      if (_resendAfter(envelope, attempt) case final next?) {
        return _Done(_DataResend(next));
      }
      return _Failed(failure(answer, call, envelope: envelope));
    }
    final _DataRead<R> read;
    try {
      read = await decodeJsonBody(
        answer,
        _dataAnswerReader(operation.name, decodeResult),
        offIsolateAbove: configuration.decodeOffIsolateAbove,
      );
    } on Object catch (cause, stack) {
      // A body that does not decode holds no errors, so it carries no refusal either.
      return _Failed(undecodable(answer, call, cause, stack));
    }
    if (_resendAfter(read.envelope, attempt) case final next?) {
      return _Done(_DataResend(next));
    }
    if (read.failure case (final cause, final stack)) {
      return _Failed(undecodable(answer, call, cause, stack));
    }
    if (read.envelope.hasErrors || !read.found) {
      return _Failed(failure(answer, call, envelope: read.envelope));
    }
    return _Done(_DataAnswered(read.result as R));
  }

  /// Returns the attempt a persisted query's refusal among [envelope]'s errors asks for next, or
  /// `null` where [attempt] sent no digest or no error is a refusal (`transport.data.apq-refusal`).
  PersistedQueryAttempt? _resendAfter(
    ErrorEnvelope envelope,
    PersistedQueryAttempt attempt,
  ) {
    if (attempt.digest == null) return null;
    return switch (_persistedQueries.read(envelope.errors, attempt)) {
      PersistedQueryRefusal.unsupported => const PersistedQueryAttempt(
        digest: null,
        sendsDocument: true,
      ),
      PersistedQueryRefusal.register => PersistedQueryAttempt(
        digest: attempt.digest,
        sendsDocument: true,
      ),
      null => null,
    };
  }

  /// Checks what a call sends and fixes what every attempt of it sends the same, or refuses it with
  /// `ConfigurationException` before any request.
  ///
  /// The checks run in this order: the credential and the language, the policy and the budgets,
  /// the caller's headers, a buffered request that asks for an event stream, the media type of each
  /// part of a form, the `If-Match`, then the `Idempotency-Key`, drawn last, once nothing else can
  /// refuse the call. A caller's header may name none the client writes itself, and on an event
  /// stream that includes the `Accept` asking for it, which the call's own headers would otherwise
  /// replace; and every header name and value is one each client the transport sends through
  /// carries, so none fails as the request is written and is read as one that never arrived.
  PreparedCall prepare(
    OperationDeclaration operation, {
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    RequestBody? body,
    required String accept,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  }) {
    checkCredential(configuration.credential);
    checkLanguage(configuration.language);
    final policy = options?.retry ?? configuration.retry;
    checkRetryPolicy(policy);
    final callBudget = options?.timeout;
    if (callBudget != null) {
      checkAttemptBudget(callBudget, "The call's timeout");
    }
    final stream = accept == eventStreamMediaType;
    final sent = <String, String>{'Accept': accept};
    for (final MapEntry(key: name, value: value) in headers.entries) {
      final lowered = name.toLowerCase();
      if (_clientHeaders.contains(lowered)) {
        throw ConfigurationException(
          '`$name` is a header the client writes itself, from its credential, its language, the '
          "call's own arguments or the SDK it is: leave it out of the call's headers.",
        );
      }
      if (stream && lowered == 'accept') {
        // The open asks for the stream, as `X-Mountaya-Client` names the SDK: the client's header,
        // refused rather than replaced or let through.
        throw ConfigurationException(
          '`$name` is a header the client writes itself on an event stream, whose open asks for '
          "`text/event-stream`: leave it out of the stream's headers.",
        );
      }
      if (!_isHeaderName(name)) {
        throw ConfigurationException(
          '`$name` is no header name: a header name is a token of letters, digits and `-`.',
        );
      }
      if (!isCarriedHeaderValue(value)) {
        throw ConfigurationException(
          'The header `$name` holds a control character or a character outside ASCII, which no '
          'header carries.',
        );
      }
      sent[lowered == 'accept' ? 'Accept' : name] = value;
    }
    if (!stream) checkStreamRefusal(sent['Accept']);

    Uint8List? bytes;
    switch (body) {
      case null:
        break;
      case JsonBody(:final json):
        sent['Content-Type'] = 'application/json';
        bytes = encodeJsonBody(json);
      case MultipartBody():
        final (contentType, form) = writeFormBody(body);
        sent['Content-Type'] = contentType;
        bytes = form;
    }

    final origins = configuration.baseUrls;
    final url = requestAddress(
      switch (operation.surface) {
        Surface.rest => origins.rest,
        Surface.tiles => origins.tiles,
        Surface.data => origins.data,
      },
      operation.path,
      pathParameters: pathParameters,
      query: query,
    );
    final tag = conditionalTagFor(
      declared: operation.isConditional,
      given: ifMatch,
    );
    final key = idempotencyKeyFor(
      declared: operation.declaresIdempotencyKey,
      given: idempotencyKey,
      draw: random.cryptographicUuid,
    );
    return PreparedCall(
      operation: operation,
      url: url,
      headers: sent,
      body: bytes,
      idempotencyKey: key,
      ifMatch: tag,
      policy: policy,
      waitBudget: policy.waitBudget,
      attemptBudget: attemptBudget(
        call: callBudget,
        client: configuration.timeout,
        // An event stream declares no budget of its own, and neither does an operation whose
        // `timeout` is none or zero: its attempt waits the client's.
        operation: switch (operation.timeout) {
          final declared? when !stream && declared > Duration.zero => declared,
          _ => null,
        },
      ),
      signal: options?.signal,
    );
  }

  /// Sends a call's attempts until one settles it, and returns what [read] makes of the answer that
  /// did.
  ///
  /// An attempt that fails is repeated where the contract repeats it and the wait its answer names
  /// fits the call's budget; otherwise the call throws the error its last attempt raised. Every
  /// error carries the call's `Idempotency-Key`, and an aborted call throws its signal's reason,
  /// during a wait included.
  Future<T> _run<T>(
    PreparedCall call,
    Future<_Settled<T>> Function(TransportAnswer answer) read,
  ) async {
    var attempt = 0;
    var counted = 0;
    var waited = Duration.zero;
    while (true) {
      call.signal?.throwIfAborted();
      final outcome = await _attempt(call);
      final MountayaException failure;
      int? status;
      ApiErrorCode? code;
      Duration? retryAfter;
      switch (outcome) {
        case _Answered(:final answer):
          report(answer, call, attempt);
          final settled = await read(answer);
          switch (settled) {
            case _Done(:final value):
              return value;
            case _Failed(:final error):
              failure = carryingKey(error, call.idempotencyKey);
              status = answer.status;
              code = error is ApiException ? error.code : null;
              final header = answer.header('Retry-After');
              retryAfter = header == null
                  ? null
                  : parseRetryAfter(header, clock.now());
          }
        case _Unanswered(:final cause, :final stack):
          failure = ConnectionException(
            idempotencyKey: call.idempotencyKey,
            cause: cause,
            causeStackTrace: stack,
          );
      }
      final keyed = call.idempotencyKey != null;
      if (!isRetryable(
        attempt: counted,
        status: status,
        code: code,
        idempotent: call.operation.idempotent,
        keyed: keyed,
        policy: call.policy,
      )) {
        throw failure;
      }
      final keyInUse =
          status == 409 && code == ApiErrorCode.idempotencyKeyInUse;
      final wait = backoffDelay(
        attempt: counted,
        draw: random.unitDraw(),
        policy: call.policy,
        waitBudget: call.waitBudget,
        retryAfter: retryAfter,
        waited: waited,
        minimum: keyInUse ? keyInUseMinimum : Duration.zero,
      );
      if (wait == null) throw failure;
      await waitBeforeRetry(wait, call.signal);
      waited += wait;
      attempt += 1;
      if (!keyInUse) counted += 1;
    }
  }

  /// Sends one attempt within the call's budget, the wait for a first session token and the read
  /// of the body included.
  Future<_Outcome> _attempt(PreparedCall call) async {
    final attempt = AbortSignal();
    final budget = Timer(
      call.attemptBudget,
      () => abortHandingOn(attempt, const _BudgetSpent()),
    );
    void Function() removeCaller = () {};
    if (call.signal case final signal?) {
      removeCaller = onAbort(signal, () {
        if (signal.reason case final reason?) abortHandingOn(attempt, reason);
      });
    }
    try {
      final answer = await raceAbort(_exchange(call, attempt), attempt);
      return _Answered(answer);
    } on Object catch (error, stack) {
      final caller = call.signal;
      if (caller != null &&
          caller.isAborted &&
          identical(error, caller.reason)) {
        Error.throwWithStackTrace(error, stack);
      }
      if (error is _BudgetSpent) return const _Unanswered(null, null);
      if (error is MountayaException) {
        Error.throwWithStackTrace(
          carryingKey(error, call.idempotencyKey),
          stack,
        );
      }
      if (error is Error) rethrow;
      return _Unanswered(error, stack);
    } finally {
      budget.cancel();
      removeCaller();
    }
  }

  Future<TransportAnswer> _exchange(
    PreparedCall call,
    AbortSignal attempt,
  ) async {
    final request = await this.request(call, attempt);
    final response = await raceAbort(httpClient.send(request), attempt);
    final chunks = await readBody(response.stream, attempt);
    return TransportAnswer(
      response.statusCode,
      lowercaseHeaders(response.headers),
      chunks,
    );
  }

  /// Writes one attempt of [call]: the credential's headers as its session token reads now, after
  /// waiting for a first one where its source reports one on its way, bounded by [attempt], and
  /// [position] as the `Last-Event-ID` a stream's reopen resumes from.
  ///
  /// What is read for this attempt alone, the session token, the visitor's `Cookie` and the
  /// position, is held to what a header carries here, and refused with `ConfigurationException`
  /// before the request leaves the process rather than failing as it is written.
  Future<http.BaseRequest> request(
    PreparedCall call,
    AbortSignal attempt, {
    String? position,
  }) async {
    final method = call.operation.method.toUpperCase();
    final projection = await _credentialHeaders(
      call.operation.credentials,
      attempt,
      isRead: isReadRequest(call.operation.method, call.operation.credentials),
    );
    final cookies = projection.cookies?.call(call.url);
    if (cookies != null && !isCarriedHeaderValue(cookies)) {
      throw ConfigurationException(
        "The visitor's `Cookie` holds a control character or a character outside ASCII, which no "
        "header carries: answer the header the visitor's session writes, or none.",
      );
    }
    if (position != null && !isCarriedHeaderValue(position)) {
      throw ConfigurationException(
        "The id of the stream's last record holds a control character or a character outside "
        'ASCII, which no header carries, so the stream cannot be opened again from it: open it '
        'anew.',
      );
    }
    final request = http.AbortableRequest(
      method,
      call.url,
      abortTrigger: attempt.whenAborted,
    )..followRedirects = false;
    request.headers.addAll(call.headers);
    request.headers.addAll(projection.headers);
    request.headers[clientIdentityHeader] = clientIdentity;
    if (call.idempotencyKey case final key?) {
      request.headers[idempotencyKeyHeader] = key;
    }
    if (call.ifMatch case final tag?) request.headers[ifMatchHeader] = tag;
    if (cookies != null) request.headers[cookieHeader] = cookies;
    if (position != null) request.headers[lastEventIdHeader] = position;
    if (call.body case final bytes?) request.bodyBytes = bytes;
    return request;
  }

  Future<CredentialProjection> _credentialHeaders(
    CredentialDeclaration declaration,
    AbortSignal attempt, {
    required bool isRead,
  }) async {
    final credential = configuration.credential;
    ResolvedSession? session;
    if (credential case PublishableCredential(
      :final sessionToken?,
    ) when !declaration.takesNoCredential) {
      SessionSnapshot? snapshot;
      if (sessionToken case SourceSessionToken(
        :final source,
      ) when !declaration.requiresSecretKey) {
        snapshot = await awaitFirstToken(source, attempt);
      }
      session = resolveSession(sessionToken, snapshot);
    }
    return projectCredential(
      credential,
      session,
      configuration.language,
      declaration,
      isRead: isRead,
    );
  }

  /// Tells the client's hook of an attempt an answer came back to, in a guarded zone that drops
  /// what it throws, synchronously or later.
  void report(TransportAnswer answer, PreparedCall call, int attempt) {
    final hook = configuration.onResponse;
    if (hook == null) return;
    final report = ResponseReport(
      operationId: call.operation.operationId,
      surface: call.operation.surface,
      status: answer.status,
      attempt: attempt,
      isReplayed: answer.header('Idempotent-Replayed')?.toLowerCase() == 'true',
      requestId: answer.header(requestIdHeader),
      rateLimit: rateLimitOf(answer),
    );
    runZonedGuarded(() => hook(report), (_, _) {});
  }

  /// The error a failing answer raises, its next step sharpened by what the call's operation
  /// declares.
  ApiException failure(
    TransportAnswer answer,
    PreparedCall call, {
    ErrorEnvelope? envelope,
  }) {
    final read = envelope ?? readErrorEnvelope(answer.body);
    final now = clock.now();
    final error = ApiException.of(
      answer.status,
      errors: read.errors,
      metadata: read.metadata,
      retryAfter: _wholeSeconds(answer, now),
      requestId: answer.header(requestIdHeader),
      rateLimit: rateLimitOf(answer),
      etag: answer.header('ETag'),
      idempotencyKey: call.idempotencyKey,
    );
    return answeredAs(
      error,
      answeredAt: now,
      actsAsMember:
          call.operation.credentials.actingUser == ActingUser.required,
      requiresSecretKey: call.operation.credentials.requiresSecretKey,
    );
  }

  /// The error a success whose body does not decode raises: the base `ApiException`, carrying the
  /// status and what the headers said, with the decoder's failure riding along as its cause.
  ApiException undecodable(
    TransportAnswer answer,
    PreparedCall call,
    Object cause,
    StackTrace stack,
  ) => ApiException(
    answer.status,
    requestId: answer.header(requestIdHeader),
    rateLimit: rateLimitOf(answer),
    idempotencyKey: call.idempotencyKey,
    cause: cause,
    causeStackTrace: stack,
  );

  /// The state an answer's rate-limit headers describe, or `null` where they describe none.
  RateLimitState? rateLimitOf(TransportAnswer answer) => readRateLimit(
    answer.header('RateLimit-Policy'),
    answer.header('RateLimit'),
  );

  /// The whole seconds an answer's `Retry-After` names, an HTTP date's distance rounded up by
  /// `parseRetryAfter`, so a caller who schedules from it never comes back early.
  Duration? _wholeSeconds(TransportAnswer answer, DateTime now) {
    final header = answer.header('Retry-After');
    return header == null ? null : parseRetryAfter(header, now);
  }
}

/// What a call's reader makes of an answer.
sealed class _Settled<T> {
  const _Settled();
}

/// An answer that settles the call with [value].
final class _Done<T> extends _Settled<T> {
  /// A settled [value].
  const _Done(this.value);

  /// What the call answers.
  final T value;
}

/// An answer that failed with [error], which the call repeats or throws.
final class _Failed<T> extends _Settled<T> {
  /// A failure of [error].
  const _Failed(this.error);

  /// What the answer raised.
  final MountayaException error;
}

sealed class _Outcome {
  const _Outcome();
}

final class _Answered extends _Outcome {
  const _Answered(this.answer);
  final TransportAnswer answer;
}

final class _Unanswered extends _Outcome {
  const _Unanswered(this.cause, this.stack);
  final Object? cause;
  final StackTrace? stack;
}

/// The reason an attempt is aborted with once its budget is spent.
final class _BudgetSpent implements Exception {
  const _BudgetSpent();
}

sealed class _DataOutcome<R> {
  const _DataOutcome();
}

final class _DataAnswered<R> extends _DataOutcome<R> {
  const _DataAnswered(this.result);
  final R result;
}

final class _DataResend<R> extends _DataOutcome<R> {
  const _DataResend(this.next);
  final PersistedQueryAttempt next;
}

final class _DataRead<R> {
  const _DataRead(
    this.envelope, {
    required this.found,
    this.result,
    this.failure,
  });
  final ErrorEnvelope envelope;
  final bool found;
  final R? result;

  /// What a `data` that is no object raised, held rather than thrown so that a persisted query's
  /// refusal among the errors is read before it.
  final (Object, StackTrace)? failure;
}

/// Returns [work]'s value, or throws [signal]'s reason where the signal aborts first.
///
/// A failure [work] meets after the signal won is dropped.
@internal
Future<T> raceAbort<T>(Future<T> work, AbortSignal signal) {
  final settled = Completer<T>();
  if (signal.isAborted) {
    work.ignore();
    return Future.error(signal.reason ?? StateError('aborted'));
  }
  final remove = onAbort(signal, () {
    if (!settled.isCompleted) {
      settled.completeError(signal.reason ?? StateError('aborted'));
    }
  });
  unawaited(
    work.then(
      (value) {
        remove();
        if (!settled.isCompleted) settled.complete(value);
      },
      onError: (Object error, StackTrace stack) {
        remove();
        if (!settled.isCompleted) settled.completeError(error, stack);
      },
    ),
  );
  return settled.future;
}

/// Reads [stream] whole, or throws [signal]'s reason where it aborts first, letting the body go.
///
/// It answers the chunks in the order the network handed them over and joins none of them, so a
/// body decoded off the calling isolate is handed over from its chunks (SPEC.md section 4).
@internal
Future<List<Uint8List>> readBody(Stream<List<int>> stream, AbortSignal signal) {
  final read = Completer<List<Uint8List>>();
  final chunks = <Uint8List>[];
  StreamSubscription<List<int>>? subscription;
  void Function() remove = () {};
  subscription = stream.listen(
    (chunk) {
      if (chunk.isEmpty) return;
      chunks.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
    },
    onError: (Object error, StackTrace stack) {
      remove();
      unawaited(subscription?.cancel());
      if (!read.isCompleted) read.completeError(error, stack);
    },
    onDone: () {
      remove();
      if (!read.isCompleted) read.complete(chunks);
    },
    cancelOnError: true,
  );
  remove = onAbort(signal, () {
    unawaited(subscription?.cancel());
    if (!read.isCompleted) {
      read.completeError(signal.reason ?? StateError('aborted'));
    }
  });
  return read.future;
}

/// Returns [headers] with their names in lower case.
@internal
Map<String, String> lowercaseHeaders(Map<String, String> headers) => {
  for (final MapEntry(:key, :value) in headers.entries)
    key.toLowerCase(): value,
};

/// Returns the reader of a page's `data`, built here so the closure an isolate is sent captures the
/// row decoder and nothing of the walk.
List<R> Function(Object? json) _pageReader<R>(
  R Function(Object? json) decodeRow,
) =>
    (json) => _rows(json, decodeRow);

List<R> _rows<R>(Object? json, R Function(Object? json) decodeRow) {
  if (json is! List<Object?>) {
    throw const FormatException("A page's `data` is no list.");
  }
  return [for (final row in json) decodeRow(row)];
}

Object? _openMetadata(Object? json) => json;

/// Returns the reader of an envelope, built here so the closure an isolate is sent captures the two
/// decoders and nothing of the transport.
(D, M) Function(Object? json) _envelopeReader<D, M>(
  D Function(Object? json) decodeData,
  M Function(Object? json) decodeMetadata,
) =>
    (json) => _envelope(json, decodeData, decodeMetadata);

/// Returns the reader of a Data API answer, built here so the closure an isolate is sent captures
/// the operation's name and its decoder and nothing of the transport.
_DataRead<R> Function(Object? json) _dataAnswerReader<R>(
  String operation,
  R Function(Object? json) decodeResult,
) =>
    (json) => _dataAnswer(json, operation, decodeResult);

(D, M) _envelope<D, M>(
  Object? json,
  D Function(Object? json) decodeData,
  M Function(Object? json) decodeMetadata,
) {
  if (json is! Map<String, Object?>) {
    throw const FormatException('The answer is no JSON object.');
  }
  if (!json.containsKey('data')) {
    throw const FormatException('The envelope carries no `data`.');
  }
  final extensions = json['extensions'];
  final Object? metadata;
  if (extensions == null) {
    metadata = null;
  } else if (extensions is Map<String, Object?>) {
    metadata = extensions['metadata'];
  } else {
    throw const FormatException("The answer's `extensions` is no object.");
  }
  return (decodeData(json['data']), decodeMetadata(metadata));
}

_DataRead<R> _dataAnswer<R>(
  Object? json,
  String operation,
  R Function(Object? json) decodeResult,
) {
  if (json is! Map<String, Object?>) {
    throw const FormatException('The answer is no JSON object.');
  }
  final envelope = readErrorEnvelopeOf(json);
  final data = json['data'];
  if (data != null && data is! Map<String, Object?>) {
    return _DataRead(
      envelope,
      found: false,
      failure: (
        const FormatException("The answer's `data` is no object."),
        StackTrace.current,
      ),
    );
  }
  final field = data is Map<String, Object?> ? data[operation] : null;
  if (field == null) return _DataRead(envelope, found: false);
  if (envelope.hasErrors) return _DataRead(envelope, found: true);
  return _DataRead(envelope, found: true, result: decodeResult(field));
}

bool _isHeaderName(String name) =>
    name.isNotEmpty &&
    name.codeUnits.every(
      (unit) =>
          (unit >= 0x30 && unit <= 0x39) ||
          (unit >= 0x41 && unit <= 0x5a) ||
          (unit >= 0x61 && unit <= 0x7a) ||
          "!#\$%&'*+-.^_`|~".codeUnits.contains(unit),
    );

extension<E> on StreamReading<(E,)> {
  /// The reading with each value taken out of the one-member record that told a value of `null`
  /// from none.
  StreamReading<E> unwrapped() => StreamReading(
    rules: rules,
    read: (FramedRecord record) {
      final read = this.read(record);
      if (read == null) return null;
      return (read.$1.$1, read.$2);
    },
    arrivingMember: arrivingMember,
  );
}

/// [facts] as a Data API query declares them: a read whatever its method, since every Data API
/// operation is a query sent over `POST` (`sdk/SPEC.md` section 1).
CredentialDeclaration _declaredRead(CredentialDeclaration facts) =>
    CredentialDeclaration(
      actingUser: facts.actingUser,
      acceptsShareToken: facts.acceptsShareToken,
      requiresSession: facts.requiresSession,
      requiresSecretKey: facts.requiresSecretKey,
      takesNoCredential: facts.takesNoCredential,
      pendingInvitee: facts.pendingInvitee,
      isRead: true,
    );
