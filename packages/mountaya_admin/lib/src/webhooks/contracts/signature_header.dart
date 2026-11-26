import 'package:meta/meta.dart';

/// What a `Mountaya-Signature` header states: when the delivery was signed, and each signature,
/// `t=<unix seconds>,v1=<signature>` with one `v1` for each secret in force.
@immutable
final class SignatureHeader {
  /// A header signed at [timestamp], written [stated], carrying [signatures].
  const SignatureHeader({
    required this.stated,
    required this.timestamp,
    required this.signatures,
  });

  /// The header's `t` as written, which is what a `v1` signs.
  final String stated;

  /// The header's `t`: the Unix time, in seconds, the delivery was signed at.
  final int timestamp;

  /// Every `v1` of the header, in the order written.
  final List<String> signatures;
}
