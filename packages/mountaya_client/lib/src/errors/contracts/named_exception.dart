/// An exception that declares the contract's name of its class as data, such as
/// `PreconditionFailedError`, which is what `isMountayaException` and `isApiException` read.
///
/// Every [Exception] the client reports is one, through `MountayaException`, the admin unit's
/// `WebhookSignatureException` among them. A type of another library's may be one too: a failure that crossed a boundary the
/// client's own classes did not, rebuilt on the far side by code of its own, declares the name it
/// was raised under, and the two predicates recognise it by that name as they recognise one of the
/// client's own (`transport.errors.structural`). A type test for `MountayaException` still tells
/// the client's own apart.
abstract interface class NamedException implements Exception {
  /// The contract's name for the failure's class, such as `PreconditionFailedError`.
  String get name;
}
