part of 'mountaya_exception.dart';

/// A webhook delivery a receiver cannot trust: a `Mountaya-Signature` header missing or malformed,
/// a signature no `v1` of it matches, or a timestamp outside the tolerance.
///
/// [reason] says which.
///
/// Answer such a delivery with a 400 and do nothing it asks. Mountaya repeats a delivery that
/// failed, so a refusal a wrong secret or a wrong clock caused costs an attempt and not the event.
/// It is of the family `isMountayaException` recognises, and never an error the API answered.
///
/// Receiving a delivery is the admin unit's, so it is package-scoped here: the client's barrel
/// leaves it out, and `mountaya_admin`'s publishes it, with the exemption that says so (SPEC.md
/// section 7). It is in the ladder because no class of another package can extend its root, so
/// `on MountayaException` catches a refused delivery as it catches every other failure.
final class WebhookSignatureException extends MountayaException {
  /// A refusal for [reason] saying [message].
  WebhookSignatureException(this.reason, {required String message})
    : super._(message);

  /// Why the delivery was refused.
  final WebhookSignatureReason reason;

  @override
  String get name => 'WebhookSignatureError';
}
