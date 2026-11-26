import 'dart:async';

import 'package:http/http.dart' as http;

import '../../abort/contracts/abort_signal.dart';
import '../../credentials/contracts/credential.dart';
import '../../credentials/contracts/session_token.dart';
import '../../credentials/rules/is_carried_header_value.dart';
import '../../credentials/rules/project_credential.dart';
import '../../credentials/rules/resolve_session.dart';
import '../../errors/contracts/mountaya_exception.dart';
import '../../events/contracts/event_record.dart';
import '../../events/contracts/event_stream.dart';
import '../../events/rules/stream_reading_for.dart';
import '../../generated/accessors/agent.dart';
import '../../generated/accessors/data.dart';
import '../../generated/accessors/studio.dart';
import '../../generated/accessors/studio_organizations.dart'
    show postOrganizationLookupDeclaration;
import '../../generated/accessors/tiles.dart';
import '../../generated/generated_surface.dart';
import '../../pagination/engines/page_walk.dart';
import '../../retry/contracts/retry_policy.dart';
import '../../retry/rules/attempt_budget.dart';
import '../../retry/rules/check_retry_policy.dart';
import '../../seams/contracts/random_source.dart';
import '../../seams/engines/system_random_source.dart';
import '../contracts/base_urls.dart';
import '../contracts/binary_response.dart';
import '../contracts/operation_caller.dart';
import '../contracts/operation_declaration.dart';
import '../contracts/request_options.dart';
import '../contracts/response.dart';
import '../contracts/response_report.dart';
import '../contracts/transport_configuration.dart';
import '../rules/client_identity.dart';
import '../rules/is_tile_request.dart';
import 'shared_http_client.dart';
import 'transport.dart';

/// What every route a map fetches for itself declares, the model's `templates`: it acts as nobody,
/// takes a share token on its own, and requires no session token.
const CredentialDeclaration _mapRoute = CredentialDeclaration(
  actingUser: ActingUser.none,
  acceptsShareToken: true,
  requiresSession: false,
  requiresSecretKey: false,
  takesNoCredential: false,
  pendingInvitee: false,
);

/// Mountaya's client: the Map Studio API, the Tile API and the GraphQL Data API, every operation
/// held to the contract's credentials, retries, errors and streams (SPEC.md section 4).
///
/// ```dart
/// final client = Mountaya(
///   credential: .publishable(key: 'pk_…', sessionToken: .source(sessions)),
///   language: 'fr',
/// );
/// ```
///
/// Every network call returns a `Future` or a `Stream`. A client is closed by whoever constructed
/// it: [close] ends its subscription to the session engine and its hold of the HTTP client it
/// shares, and leaves a client a consumer handed it open.
///
/// The transport is written against `package:http`'s `Client`. Every client handed none sends
/// through one an isolate shares, over `dart:io`'s `HttpClient`, made with the first of them and
/// keeping a connection two minutes after its last request, so a request minutes later and a
/// second client reach their origin over the connection already open; it closes once the last
/// client sending through it closes, so a command-line tool ends then. An app that wants the
/// operating system's stack hands it `CupertinoClient` on iOS or `CronetClient` on Android, and
/// every guarantee the transport makes is set on each request, so it holds under either. A
/// platform client may keep a cookie store of its own, and no cookie rides a key here: configure it
/// to keep none, an ephemeral session for `CupertinoClient`.
final class Mountaya {
  /// A client authenticating with [credential], asking for [language], or for no language in
  /// particular (`Accept-Language: *`) where it names none.
  ///
  /// [baseUrls] moves a surface's origin, each on its own. [retry] is how a failed attempt is
  /// repeated and how long the waits of one call may last together, and [timeout] what each
  /// attempt may take where the operation asks for less, each a call's to override through its
  /// `RequestOptions`. [httpClient]
  /// is the client every request is sent through, the one every client handed none shares where
  /// none is given, and it is the seam a test substitutes with `package:http`'s `MockClient`. [onResponse] is told of every
  /// attempt an answer came back to, in a guarded zone that drops what it throws. A body larger than
  /// [decodeOffIsolateAbove] bytes is decoded off the calling isolate. [random] is where the jitter
  /// and the keys are drawn from.
  ///
  /// It throws `ConfigurationException` for a credential or a language no request could carry, a
  /// negative policy, and a timeout of zero or less.
  factory Mountaya({
    required Credential credential,
    String? language,
    BaseUrls? baseUrls,
    RetryPolicy retry = RetryPolicy.standard,
    Duration timeout = const Duration(seconds: 30),
    http.Client? httpClient,
    void Function(ResponseReport report)? onResponse,
    int decodeOffIsolateAbove = 256 * 1024,
    RandomSource? random,
  }) {
    checkCredential(credential);
    checkLanguage(language);
    checkRetryPolicy(retry);
    checkAttemptBudget(timeout, "The client's timeout");
    final origins = baseUrls ?? BaseUrls.standard;
    final changes = StreamController<void>.broadcast();
    // A client handed none sends through the one every such client shares, held until it closes.
    final SharedHttpClient? shared;
    final http.Client sending;
    if (httpClient == null) {
      final held = SharedHttpClient.hold();
      shared = held;
      sending = held.client;
    } else {
      shared = null;
      sending = httpClient;
    }
    final transport = Transport(
      configuration: TransportConfiguration(
        credential: _MapHeaderReads(changes, origins.tiles).watched(credential),
        language: language,
        baseUrls: origins,
        retry: retry,
        timeout: timeout,
        onResponse: onResponse,
        decodeOffIsolateAbove: decodeOffIsolateAbove,
      ),
      httpClient: sending,
      random: random ?? SystemRandomSource(),
    );
    return Mountaya._(transport, credential, changes, shared);
  }

  Mountaya._(
    this._transport,
    this._credential,
    this._mapHeaderChanges,
    this._shared,
  ) : _surface = GeneratedSurface(_transport) {
    if (_credential case PublishableCredential(
      sessionToken: SourceSessionToken(:final source),
    )) {
      // Listening keeps the engine minting for as long as the client is open, so a headless app
      // that never renders still keeps its session fresh. The engine tells a listener the
      // snapshot it listened at, which changes no header, so only a snapshot that differs from
      // the last one read is told on.
      var read = source.snapshot;
      _hold = source.subscribe().listen((snapshot) {
        if (snapshot == read) return;
        read = snapshot;
        if (!_mapHeaderChanges.isClosed) _mapHeaderChanges.add(null);
      });
    }
  }

  final Transport _transport;
  final Credential _credential;
  final GeneratedSurface _surface;
  final StreamController<void> _mapHeaderChanges;
  StreamSubscription<void>? _hold;

  /// The client every client handed none shares, while this one holds it.
  SharedHttpClient? _shared;

  /// The language every request carries as `Accept-Language`, or `null` where the client asks for
  /// none in particular.
  ///
  /// A map given no label language of its own labels in this one.
  String? get language => _transport.configuration.language;

  /// The origins the client sends each surface's requests to.
  BaseUrls get baseUrls => _transport.configuration.baseUrls;

  /// The Map Studio API's `studio` operations, one getter to a resource:
  /// `client.studio.itineraries.postItineraryDuplicate(...)`.
  Studio get studio => _surface.studio;

  /// The Map Studio API's `agent` operations, one getter to a resource.
  Agent get agent => _surface.agent;

  /// The Tile API's operations a caller awaits.
  ///
  /// The tile routes themselves are URL templates a map fetches, and no method binds one.
  Tiles get tiles => _surface.tiles;

  /// The Data API's operations, each taking `input:`, then `select:`, then `options:`.
  Data get data => _surface.data;

  /// Returns the headers a request a map renderer makes for itself carries, for a tile, a style, a
  /// sprite or a glyph, where [url] is the Tile API's, and `null` where it is not: a request bound
  /// for any other host a style names is sent no credential at all.
  ///
  /// The headers are the client's credential as a tile route declares one: the publishable key
  /// with the session token as it reads now, or the share token alone with the visitor's `Cookie`
  /// where its source answers one, the client's language as `Accept-Language`, `*` where it names
  /// none, and the SDK that makes the request as `X-Mountaya-Client`. A session token is read and
  /// never waited for, since a renderer cannot await. It throws `ConfigurationException` where the
  /// session token read now cannot be sent, where the visitor's `Cookie` read now holds a character
  /// outside printable ASCII, which no header carries, as a request of the client's own refuses
  /// it, and for a secret key, which authenticates no route a map fetches.
  Map<String, String>? mapRequestHeaders(Uri url) {
    if (!isTileRequest(url, baseUrls.tiles)) return null;
    final credential = _transport.configuration.credential;
    final session = switch (credential) {
      PublishableCredential(:final sessionToken?) => resolveSession(
        sessionToken,
      ),
      _ => null,
    };
    final projection = projectCredential(
      credential,
      session,
      language,
      _mapRoute,
      isRead: true,
    );
    final headers = {...projection.headers};
    headers[clientIdentityHeader] = clientIdentity;
    if (projection.cookies?.call(url) case final cookies?) {
      if (!isCarriedHeaderValue(cookies)) {
        throw ConfigurationException(
          "The visitor's `Cookie` holds a control character or a character outside ASCII, which "
          "no header carries: answer the header the visitor's session writes, or none.",
        );
      }
      headers[cookieHeader] = cookies;
    }
    return headers;
  }

  /// Calls an operation this build prints no method for, by what [operation] declares, and returns
  /// its envelope with `data` read by [decodeData] and `extensions.metadata` by [decodeMetadata]
  /// (SPEC.md section 3).
  ///
  /// The call is held to every rule a printed method is: its credential's refusals, its
  /// `Idempotency-Key` and `If-Match`, its budgets, its retries and the error ladder. [headers] are
  /// the caller's own and may name none the client writes itself (the credential's,
  /// `Accept-Language`, `X-Mountaya-Client`, `Idempotency-Key`, `If-Match`, `Last-Event-ID`,
  /// `Cookie`), which is refused with `ConfigurationException`, and an `Accept` naming
  /// `text/event-stream` is refused as a buffered call: a stream is opened with [events].
  ///
  /// A body larger than the client's `decodeOffIsolateAbove` is decoded by `Isolate.run`, which
  /// sends [decodeData] and [decodeMetadata] to another isolate, so neither may capture what an
  /// isolate cannot be sent, such as an HTTP client, a socket or a receive port.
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
  }) => _transport.send(
    operation,
    decodeData: decodeData,
    decodeMetadata: decodeMetadata,
    pathParameters: pathParameters,
    query: query,
    headers: headers,
    body: body,
    idempotencyKey: idempotencyKey,
    ifMatch: ifMatch,
    options: options,
  );

  /// Opens an event stream by what [operation] declares, and returns its frames, each carrying the
  /// record it was read from, its `data` the text it carried.
  ///
  /// A stream the client knows the vocabulary of is read by its rules: an agent run's ends on
  /// `done`, and a collaboration feed reads its snapshots and live frames apart. A stream it knows
  /// no vocabulary for is read as a feed: no event ends it, it is opened again after every close on
  /// a collaboration feed's schedule, every record's `id:` moves its position, and only `reconnect`
  /// is read for what it says.
  ///
  /// An open carries the client's headers alone, as every printed stream's does: the credential,
  /// the language, `X-Mountaya-Client`, the `Last-Event-ID` a reopen resumes from, and the `Accept`
  /// that asks for `text/event-stream`. It takes no header of the caller's.
  EventStream<EventRecord> events(
    OperationDeclaration operation, {
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestOptions? options,
  }) => _transport.openEvents(
    operation,
    reading: streamReadingFor<EventRecord>(
      operation.operationId,
      vocabularyNamed(operation.operationId),
      (record) =>
          EventRecord(data: record.data, event: record.event, id: record.id),
    ),
    pathParameters: pathParameters,
    query: query,
    options: options,
  );

  /// Calls a Data API operation by what [operation] declares with [input], the document narrowed to
  /// [select] where one is given and validated against the operation's `selection` first, and
  /// returns the operation's own field decoded by [decodeResult].
  ///
  /// A selection outside the tree is refused with `SelectionException` before any request, and an
  /// answer without the operation's field is a `DataException`.
  ///
  /// An answer larger than the client's `decodeOffIsolateAbove` is decoded by `Isolate.run`, which
  /// sends [decodeResult] to another isolate, so it may not capture what an isolate cannot be sent,
  /// such as an HTTP client, a socket or a receive port.
  Future<R> query<R>(
    DataOperation operation, {
    required Object? input,
    required R Function(Object? json) decodeResult,
    Map<String, Object?>? select,
    RequestOptions? options,
  }) => _transport.data(
    operation,
    input: input,
    decodeResult: decodeResult,
    select: select,
    options: options,
  );

  /// Walks the paged listing [operation] answers, one row at a time, each read by [decodeRow], and
  /// requests a page only once the rows before it were handed on (`transport.pagination.walk`).
  ///
  /// A listing this build prints is walked through its own method, `walk` before its operation's
  /// name, `client.studio.itineraries.walkGetItineraries(...)`, which takes the operation's typed
  /// query and reads each row as its printed type: this one is for a listing it prints no method
  /// for, by what [operation] declares.
  ///
  /// The walk replaces the `limit` and `cursor` of [query] and sends the rest of it, filters and
  /// `sort` included, on every request, and [headers], the caller's own, on every request too, held
  /// to what `send` holds a caller's headers to; it resumes from a `cursor` [query] holds. It follows every
  /// page for as long as a `next_cursor` names one, an empty page included, and stops at a null
  /// `next_cursor`, at [maxPages] requests, which raises nothing, or at a cursor it has already
  /// sent, which raises the base `ApiException`. A [pageSize] outside 1 to [PageWalk.maxPageSize] or a
  /// [maxPages] under 1 is a `ConfigurationException` before any request. A cancelled subscription
  /// requests no further page, and an aborted signal ends the stream with the signal's reason.
  ///
  /// A page larger than the client's `decodeOffIsolateAbove` is decoded by `Isolate.run`, which
  /// sends [decodeRow] to another isolate, so it may not capture what an isolate cannot be sent,
  /// such as an HTTP client, a socket or a receive port.
  Stream<R> walk<R>(
    OperationDeclaration operation, {
    required R Function(Object? json) decodeRow,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    int pageSize = PageWalk.defaultPageSize,
    int? maxPages,
    RequestOptions? options,
  }) => _transport.walk(
    operation,
    decodeRow: decodeRow,
    pathParameters: pathParameters,
    query: query,
    headers: headers,
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Ends what the client holds: its subscription to the session engine, and its hold of the HTTP
  /// client every client handed none shares, which goes on sending for every other client still
  /// open and closes once the last one closes.
  ///
  /// A client a consumer handed it is the consumer's, and stays open.
  Future<void> close() async {
    final hold = _hold;
    _hold = null;
    await hold?.cancel();
    await _mapHeaderChanges.close();
    final shared = _shared;
    _shared = null;
    shared?.release();
  }
}

/// What the elements package reads of a client to sign the requests a map makes for itself: the
/// credential and when the headers a map's request carries change.
///
/// It is package-scoped, as `sdk-swift` and `sdk-kotlin` keep both internal: no library a consumer
/// imports exports it, and the elements package reaches it through this file alone, with the
/// `implementation_imports` exemption that says so (SPEC.md section 7).
extension ClientMapReads on Mountaya {
  /// The credential every request is authenticated with, as the client was handed it.
  ///
  /// Its `toString` names each key and token by its prefix alone.
  Credential get credential => _credential;

  /// A signal told each time the headers [Mountaya.mapRequestHeaders] answers change, so a
  /// renderer that takes headers as values sets them again: as the session engine the credential
  /// carries mints a token, and as a read the client makes, for a request of its own or for
  /// [Mountaya.mapRequestHeaders], of a session token a function answers, or of a share link
  /// visitor's cookies for an address of the Tile API, answers otherwise than the read before it.
  ///
  /// A function or a cookie source is read only where a request asks, so a change no request reads
  /// is told at the next read.
  Stream<void> get mapHeaderChanges => _mapHeaderChanges.stream;

  /// Reads the address [url] of the Tile API that a map fetches for itself, as the operation
  /// [operationId] declares it, through the transport every operation is called through, and
  /// answers the bytes it answered: the credential as every such route declares one, the client's
  /// language, its retries, its budgets and its error ladder, and [signal]'s cancellation.
  ///
  /// A map's readout reads the elevation source the layers catalogue names so, its TileJSON at
  /// the catalogue's `elevation.url` and each tile at the template that TileJSON states, under the
  /// credential the map draws its base map with (`map.readout.open`). An address outside the
  /// client's Tile API, which no credential of the client's is sent to, is refused with
  /// `ConfigurationException` before any request, as `sdk-swift`'s `mapFile(at:operationId:)`
  /// refuses it.
  Future<BinaryResponse> readMapAddress(
    Uri url, {
    required String operationId,
    AbortSignal? signal,
  }) async {
    final tiles = baseUrls.tiles;
    if (!isTileRequest(url, tiles)) {
      throw ConfigurationException(
        '`$url` is no address of the Tile API at `$tiles`, so the map reads nothing there.',
      );
    }
    var base = tiles.normalizePath().path;
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    final path = url.normalizePath().path.substring(base.length);
    return _transport.binary(
      OperationDeclaration(
        surface: Surface.tiles,
        operationId: operationId,
        method: 'GET',
        // The address is filled in already: no placeholder is left to fill.
        path: path.replaceAll('{', '%7B').replaceAll('}', '%7D'),
        idempotent: true,
        timeout: _mapRouteBudget,
        credentials: _mapRoute,
        declaresIdempotencyKey: false,
        isConditional: false,
        success: SuccessKind.binary,
        successStatuses: const [200],
        errorStatuses: const [400, 401, 402, 403, 404, 429, 500, 504],
        tasks: const [],
        successHeaders: const {},
      ),
      query: url.hasQuery ? url.queryParametersAll : null,
      options: RequestOptions(signal: signal),
    );
  }

  /// The time budget of one attempt of the read a map makes of its organization,
  /// `postOrganizationLookup` as the map sends it, naming no budget of its own
  /// (`transport.timeout.budget`): the larger of the client's `timeout` and the operation's own
  /// plus five seconds, 35 seconds where the client names none.
  ///
  /// A map draws its watermark once one attempt has waited this long with no answer, even while
  /// the read's further attempts go on (`geo.organization.watermark`).
  Duration get organizationReadBudget => attemptBudget(
    call: null,
    client: _transport.configuration.timeout,
    operation: postOrganizationLookupDeclaration.timeout,
  );
}

/// The budget the API states for every route a map fetches for itself, as it states for every
/// Tile API operation.
const Duration _mapRouteBudget = Duration(seconds: 30);

/// What a unit of the client printed outside this package reads of a client: the transport every
/// one of its operations is called through, as `GeneratedSurface` calls the core's.
///
/// It is package-scoped, as the contract leaves how a unit reaches the core's transport to each SDK
/// and publishes no name for it: no library a consumer imports exports it, and the admin unit's
/// `ClientAdmin` reaches it through this file alone, with the `implementation_imports` exemption
/// that says so (SPEC.md section 7). An application calls the unit as it calls the core, never
/// through this.
extension ClientUnitReads on Mountaya {
  /// The transport every operation of the client is called through: its credential, its retries,
  /// its budgets and its error ladder.
  OperationCaller get operationCaller => _transport;
}

/// What the client notes of each read of a credential whose headers can change between two reads,
/// a session token a function answers and a share link visitor's cookies for the Tile API, so that
/// [ClientMapReads.mapHeaderChanges] is told where a read answers otherwise than the one before
/// it.
final class _MapHeaderReads {
  _MapHeaderReads(this._changes, this._tiles);

  final StreamController<void> _changes;
  final Uri _tiles;
  bool _isTokenRead = false;
  String? _token;
  bool _isCookieRead = false;
  String? _cookies;

  /// [credential], its session token's function or its cookie source read as it was and each
  /// answer noted: the very credential where neither can change.
  Credential watched(Credential credential) => switch (credential) {
    PublishableCredential(
      :final key,
      sessionToken: FunctionSessionToken(:final read),
    ) =>
      PublishableCredential(
        key: key,
        sessionToken: SessionToken.function(() {
          final token = read();
          _noteToken(token);
          return token;
        }),
      ),
    ShareCredential(:final token, cookies: final source?) => ShareCredential(
      token: token,
      cookies: (url) {
        final cookies = source(url);
        if (isTileRequest(url, _tiles)) _noteCookies(cookies);
        return cookies;
      },
    ),
    _ => credential,
  };

  void _noteToken(String? token) {
    final changed = _isTokenRead && token != _token;
    _isTokenRead = true;
    _token = token;
    if (changed) _tell();
  }

  void _noteCookies(String? cookies) {
    final changed = _isCookieRead && cookies != _cookies;
    _isCookieRead = true;
    _cookies = cookies;
    if (changed) _tell();
  }

  void _tell() {
    if (!_changes.isClosed) _changes.add(null);
  }
}
