part of 'mountaya_exception.dart';

/// A request that never arrived, so no status answered it: a dropped connection, a body that broke
/// off, or an attempt that spent its time budget.
///
/// A cancelled call is not one: it settles with its `AbortSignal`'s own reason, since a connection
/// failure is repeated and a repeat after the caller left is a request nobody is waiting for. No
/// request id rides one, since no answer came, and the client never makes one up.
final class ConnectionException extends MountayaException {
  /// A request that never arrived, the platform's failure riding along as [cause] where there is
  /// one; a spent budget has none.
  ConnectionException({
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super._('the request never arrived');

  @override
  String get name => 'ConnectionError';
}
