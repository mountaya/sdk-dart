/// Why a webhook delivery was refused, spelled as the contract spells it.
///
/// It is package-scoped, as `WebhookSignatureException` is: the admin unit's barrel publishes it
/// and the client's leaves it out (SPEC.md section 7).
///
/// It is open, as every vocabulary the contract may grow is: a reason a later contract adds is one
/// more value, so a `switch` over it ends in a default arm. It is erased at run time, so a caller
/// compares values.
extension type const WebhookSignatureReason._(String value) {
  /// A request that carries no `Mountaya-Signature` header, or one holding white space alone.
  static const WebhookSignatureReason missingHeader = WebhookSignatureReason._(
    'missing-header',
  );

  /// A header that is not `t=<unix seconds>,v1=<signature>`: no `t` or more than one, a `t` that is
  /// not whole seconds in digits alone, no `v1`, or an element that is no `key=value` pair.
  static const WebhookSignatureReason malformedHeader =
      WebhookSignatureReason._('malformed-header');

  /// A header no `v1` of which is the signature of this body under this secret.
  static const WebhookSignatureReason signature = WebhookSignatureReason._(
    'signature',
  );

  /// A signature that verifies, made further from the receiver's clock than the tolerance, either
  /// way.
  static const WebhookSignatureReason timestamp = WebhookSignatureReason._(
    'timestamp',
  );
}
