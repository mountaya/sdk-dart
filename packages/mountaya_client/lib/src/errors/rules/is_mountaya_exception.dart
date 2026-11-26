import '../contracts/named_exception.dart';

/// The contract's name of every class an answer of the API raises.
const Set<String> _apiNames = {
  'ApiError',
  'BadRequestError',
  'AuthenticationError',
  'BillingError',
  'ForbiddenError',
  'NotFoundError',
  'MethodNotAllowedError',
  'ConflictError',
  'IdempotencyKeyInUseError',
  'IdempotentAnswerUnavailableError',
  'PreconditionFailedError',
  'PayloadTooLargeError',
  'RateLimitError',
  'ServerError',
  'DataError',
};

/// The contract's name of every class of the family.
const Set<String> _familyNames = {
  ..._apiNames,
  'ConnectionError',
  'ConfigurationError',
  'SelectionError',
  'WebhookSignatureError',
};

/// Returns whether [value] is an error of the family, read by the name its type declares as data
/// rather than by its class (`transport.errors.structural`): a value that declares no name of the
/// family is none of its errors, whatever status it carries, and a [NamedException] of a type the
/// client did not build that declares one is, as one of the client's own is.
///
/// An obfuscated build renames classes, and the declared name survives it.
bool isMountayaException(Object? value) =>
    value is NamedException && _familyNames.contains(value.name);

/// Returns whether [value] is an error the API answered, a Data API answer carrying errors under a
/// success included, read by the name its type declares as data, whatever type declares it.
///
/// The admin unit's `WebhookSignatureException` is of the family and never one of these.
bool isApiException(Object? value) =>
    value is NamedException && _apiNames.contains(value.name);
