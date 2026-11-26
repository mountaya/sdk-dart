import 'package:meta/meta.dart';

import '../../selection/contracts/field_selection.dart';

/// The three public surfaces of the contract, each with its own origin
/// (`transport.base-urls`).
enum Surface {
  /// The Map Studio API, `rest` in `sdk/model.json`.
  rest,

  /// The Tile API, `tiles` in `sdk/model.json`.
  tiles,

  /// The GraphQL Data API, `data` in `sdk/model.json`.
  data,
}

/// What an operation declares about the user it acts as, its `x-acting-user`.
enum ActingUser {
  /// The session token must name a user.
  required,

  /// The operation acts as a user where the token names one.
  optional,

  /// The operation acts as no user.
  none,
}

/// The six credential facts an operation declares (`sdk/model.json`'s `credentials`), and
/// whether it is declared a read.
///
/// Each fact is read from the contract per operation, never inferred from the method: a read may
/// act as a user, and a write may take no credential at all. A fact left out is the one no
/// operation states by default: false, and an acting user of [ActingUser.none].
@immutable
final class CredentialDeclaration {
  /// The facts as the model states them, each one left out being false and the acting user
  /// [ActingUser.none].
  const CredentialDeclaration({
    this.actingUser = ActingUser.none,
    this.acceptsShareToken = false,
    this.requiresSession = false,
    this.requiresSecretKey = false,
    this.takesNoCredential = false,
    this.pendingInvitee = false,
    this.isRead = false,
  });

  /// The user the operation acts as.
  final ActingUser actingUser;

  /// Whether a share token authenticates the operation.
  final bool acceptsShareToken;

  /// Whether every requirement names a session token.
  final bool requiresSession;

  /// Whether only a secret key authenticates the operation.
  final bool requiresSecretKey;

  /// Whether the operation takes no credential at all.
  final bool takesNoCredential;

  /// Whether the operation answers an invitee who is not yet a member.
  final bool pendingInvitee;

  /// Whether the operation is declared a read whatever its method, as every Data API query is over
  /// its `POST`, which the transport declares for each one it sends.
  ///
  /// A request sent with `GET`, `HEAD` or `OPTIONS`, in any letter case, is a read whatever this
  /// says, and every other is a write: a share token that asks for the visitor's cookies sends a
  /// read of an operation that takes no share token on the visitor's session alone, and refuses a
  /// write.
  final bool isRead;

  @override
  bool operator ==(Object other) =>
      other is CredentialDeclaration &&
      other.actingUser == actingUser &&
      other.acceptsShareToken == acceptsShareToken &&
      other.requiresSession == requiresSession &&
      other.requiresSecretKey == requiresSecretKey &&
      other.takesNoCredential == takesNoCredential &&
      other.pendingInvitee == pendingInvitee &&
      other.isRead == isRead;

  @override
  int get hashCode => Object.hash(
    actingUser,
    acceptsShareToken,
    requiresSession,
    requiresSecretKey,
    takesNoCredential,
    pendingInvitee,
    isRead,
  );
}

/// What an operation the model marks with `pagination` declares.
@immutable
final class PaginationDeclaration {
  /// The sort orders the listing takes, and the one it applies when none is named.
  const PaginationDeclaration({required this.sort, this.defaultSort});

  /// Every `sort` value the listing accepts.
  final List<String> sort;

  /// The order applied where the caller names none.
  final String? defaultSort;
}

/// How an operation answers on success.
enum SuccessKind {
  /// The JSON envelope with `data` and `extensions.metadata`.
  envelope,

  /// A Server-Sent Events stream.
  eventStream,

  /// Bytes, with the content type the server chose.
  binary,
}

/// Every fact the transport reads at request time about one REST or Tile operation, as
/// `sdk/model.json` states it.
///
/// The printer writes one per operation, and the facts gate compares each with the model; a
/// caller writes one for an operation this build prints no method for, and calls it with
/// `Mountaya.send` or `Mountaya.events` (SPEC.md section 3). The transport infers nothing a
/// declaration does not state: idempotence is [idempotent], never the method. A write that
/// declares no `Idempotency-Key` sends none, and a read may act as a user.
@immutable
final class OperationDeclaration {
  /// A declaration of every fact the transport reads, each fact left out being the one no
  /// operation states by default: on the REST surface, not idempotent, taking no credential fact,
  /// no budget of its own, no key and no condition, answering the envelope with a 200.
  const OperationDeclaration({
    this.surface = Surface.rest,
    required this.operationId,
    required this.method,
    required this.path,
    this.idempotent = false,
    this.timeout,
    this.credentials = const CredentialDeclaration(),
    this.declaresIdempotencyKey = false,
    this.isConditional = false,
    this.pagination,
    this.success = SuccessKind.envelope,
    this.successStatuses = const [200],
    this.errorStatuses = const [],
    this.tasks = const [],
    this.successHeaders = const {},
  });

  /// The surface whose origin the path is resolved against.
  final Surface surface;

  /// The contract's `operationId`, which is also the printed method's name.
  final String operationId;

  /// The HTTP method, in upper case.
  final String method;

  /// The path template, its parameters in braces: `/v1/collections/{collection_id}`.
  final String path;

  /// Whether the operation may be repeated after a 502, 503, 504 or a network failure, its
  /// `x-idempotent`.
  final bool idempotent;

  /// The operation's `x-timeout-ms`, the most the API spends on it before it answers a 504 itself,
  /// or `null` where it declares none, as an event stream does: its attempt waits the client's own
  /// budget.
  final Duration? timeout;

  /// The six credential facts.
  final CredentialDeclaration credentials;

  /// Whether the operation takes an `Idempotency-Key`, which every call to it then sends.
  final bool declaresIdempotencyKey;

  /// Whether the operation takes an `If-Match`, which a call sends only where its caller names a
  /// tag.
  final bool isConditional;

  /// The listing's pagination, where the model marks one.
  final PaginationDeclaration? pagination;

  /// How the operation answers on success.
  final SuccessKind success;

  /// The statuses its success declares.
  final List<int> successStatuses;

  /// The error statuses it declares.
  final List<int> errorStatuses;

  /// The tasks a write triggers, which name the `task` its webhook events carry.
  final List<String> tasks;

  /// The headers each success status declares, by name in the contract's order, keyed by the
  /// status: a write answering 201 the first time and 200 after names `Location` on the 201
  /// alone.
  final Map<int, List<String>> successHeaders;
}

/// Every fact the transport reads about one Data API operation, as `sdk/model.json` states it,
/// the credentials it takes and the success it answers with included, which the transport reads
/// off the declaration as it reads a REST operation's and never states on its own.
@immutable
final class DataOperation {
  /// A declaration as the model states it, its success, where it is left out, a 200 declaring no
  /// header, as every Data API operation answers.
  const DataOperation({
    required this.name,
    required this.inputType,
    required this.resultType,
    required this.timeout,
    required this.credentials,
    this.successStatuses = const [200],
    this.successHeaders = const {},
    required this.document,
    required this.selection,
  });

  /// The operation's field name on the GraphQL root, which is also the printed method's name.
  final String name;

  /// The GraphQL type of `$input`, as the document declares it (`AnalyzeGeometryInput!`).
  final String inputType;

  /// The result type's name.
  final String resultType;

  /// The attempt budget the operation asks for.
  final Duration timeout;

  /// The six credential facts: at this contract, every Data API operation requires a session
  /// token and acts as nobody.
  final CredentialDeclaration credentials;

  /// The statuses its success declares.
  final List<int> successStatuses;

  /// The headers each success status declares, by name in the contract's order, keyed by the
  /// status.
  final Map<int, List<String>> successHeaders;

  /// The full document the model prints, sent where the caller selects nothing.
  final String document;

  /// The operation's field tree: every field of its result, in the SDL's order, which is also its
  /// full selection, in the form a `select` is written in.
  ///
  /// A call's `select` is validated against it before any request, and narrows the document to
  /// the fields it names.
  final FieldSelection selection;
}
