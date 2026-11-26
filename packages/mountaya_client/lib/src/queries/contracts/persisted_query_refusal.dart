import '../../generated/api_error_code.dart';

/// What a server means when it refuses a request that sent a document's digest without the
/// document, with the words each server spells it in (`transport.data.apq-refusal`).
///
/// Both spellings of each are kept, a `message` alone or a `message` with an `extensions.code`,
/// because a client that reads only one of them misses half the servers it will meet.
enum PersistedQueryRefusal {
  /// The server does not hold the document yet and asks for it: the request is sent again with the
  /// document beside the digest.
  register(
    messages: {'PersistedQueryNotFound'},
    codes: {ApiErrorCode('PERSISTED_QUERY_NOT_FOUND')},
  ),

  /// The server declines the protocol, which opts the transport out of it for its lifetime.
  unsupported(
    messages: {'PersistedQueryNotSupported'},
    codes: {ApiErrorCode('PERSISTED_QUERY_NOT_SUPPORTED')},
  );

  const PersistedQueryRefusal({required this.messages, required this.codes});

  /// The `message` values that say it.
  final Set<String> messages;

  /// The `extensions.code` values that say it.
  final Set<ApiErrorCode> codes;

  /// The entries that decline the protocol only by their code and their message together, and only
  /// in answer to a digest-only attempt: the Data API with the extension turned off finds no
  /// operation in a body that carries no document.
  static const List<(ApiErrorCode, String)> unsupportedEntries = [
    (ApiErrorCode('GRAPHQL_VALIDATION_FAILED'), 'no operation provided'),
  ];
}
