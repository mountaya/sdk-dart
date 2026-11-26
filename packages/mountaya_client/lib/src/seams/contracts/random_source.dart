/// Where the client draws chance from: the jitter of every wait and the `Idempotency-Key` of every
/// write that declares one (SPEC.md section 4).
///
/// It is published, as both native SDKs publish theirs, so a consumer's test pins the jitter and
/// the keys a client draws the way the conformance runners do. The client's own, used where it is
/// handed none, reads the platform's cryptographic source and is published by no library.
abstract interface class RandomSource {
  /// A uniform draw from 0 to 1, taken before every wait.
  double unitDraw();

  /// A version 4 UUID in its lowercase canonical form, drawn from a cryptographic source, or `null`
  /// where the runtime offers none: a write is then sent with no key rather than one drawn from a
  /// weaker source.
  String? cryptographicUuid();
}
