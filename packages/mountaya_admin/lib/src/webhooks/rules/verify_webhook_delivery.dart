import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart'
    show ConfigurationException;
// ignore: implementation_imports
import 'package:mountaya_client/src/errors/contracts/mountaya_exception.dart'
    show WebhookSignatureException;
// ignore: implementation_imports
import 'package:mountaya_client/src/errors/contracts/webhook_signature_reason.dart'
    show WebhookSignatureReason;

import '../contracts/signature_header.dart';
import 'read_signature_header.dart';

/// What opens every endpoint's signing secret, which is keyed with the rest of it.
const String webhookSecretPrefix = 'whsk_';

/// The tolerance a delivery's timestamp is held to where the receiver states none: the value
/// `constructWebhookEvent`'s signature states, which no library a consumer imports publishes by
/// this name.
@internal
const Duration defaultWebhookTolerance = Duration(seconds: 300);

/// The last second of the year 9999, past which a `t` is written as itself.
const int _latestWrittenSeconds = 253402300799;

/// Verifies a webhook delivery and returns the envelope its body holds, as decoded JSON
/// (`transport.webhooks.verify-signature`).
///
/// [rawBody] is the body exactly as it arrived, a `Uint8List` or a `String` read as its UTF-8
/// bytes, before any JSON parser reads it; [signatureHeader] the request's `Mountaya-Signature`,
/// or `null` where it carries none; [secret] the endpoint's signing secret; [tolerance] how far the
/// signing time may lie from [now], either way, 300 seconds unless the receiver names another; and
/// [now] the receiver's time, the client's clock seam (`package:clock`) unless the caller names one.
///
/// The secret and the tolerance are checked first, each a `ConfigurationException`, the secret
/// never quoted; then the header, then the signature, then the time, each a
/// `WebhookSignatureException` of its reason, so a forged delivery is refused for its signature
/// whatever time it claims. The signature is HMAC-SHA256 keyed by the whole secret's UTF-8 bytes,
/// `whsk_` included, over `<t as written>.` and the body's bytes, in lowercase hexadecimal, and
/// every `v1` is compared with it reading every byte. Only a body that holds no JSON object at all
/// is a `ConfigurationException` carrying the decoder's failure.
///
/// It is synchronous, since nothing it does waits, and it exists on the Dart VM alone: a delivery
/// is received by a server, and the endpoint's secret never ships in an app. It is
/// `constructWebhookEvent`'s check, and no library a consumer imports publishes it, as neither
/// native SDK does.
@internal
Map<String, Object?> verifyWebhookDelivery(
  Object rawBody,
  String? signatureHeader,
  String secret, {
  Duration tolerance = defaultWebhookTolerance,
  DateTime? now,
}) {
  final body = switch (rawBody) {
    final Uint8List bytes => bytes,
    final String text => utf8.encode(text),
    final List<int> bytes => Uint8List.fromList(bytes),
    _ => throw ArgumentError.value(
      rawBody,
      'rawBody',
      'a delivery body is the bytes or the text that arrived',
    ),
  };
  if (!secret.startsWith(webhookSecretPrefix)) {
    throw ConfigurationException(
      'The webhook signing secret does not start with `$webhookSecretPrefix`: pass the signing '
      'secret of the endpoint the delivery was sent to, `$webhookSecretPrefix` included.',
    );
  }
  if (tolerance.isNegative) {
    throw ConfigurationException(
      'A tolerance of ${_seconds(tolerance)} seconds is no number of seconds from 0: pass one, or '
      'leave it out for 300.',
    );
  }
  if (isMissingSignatureHeader(signatureHeader) || signatureHeader == null) {
    throw WebhookSignatureException(
      WebhookSignatureReason.missingHeader,
      message:
          'The request carries no `Mountaya-Signature` header: pass the header the request carries, '
          'and answer a request without one with a 400.',
    );
  }
  final header = readSignatureHeader(signatureHeader);
  if (header == null) {
    throw WebhookSignatureException(
      WebhookSignatureReason.malformedHeader,
      message:
          'The `Mountaya-Signature` header is not `t=<unix seconds>,v1=<signature>`: pass the header '
          'exactly as the request carries it.',
    );
  }
  final expected = _signature(header, body, secret);
  if (!_verifies(header.signatures, expected)) {
    throw WebhookSignatureException(
      WebhookSignatureReason.signature,
      message:
          'No `v1` of the `Mountaya-Signature` header is the signature of this body under this '
          'secret: pass the body exactly as it arrived, before any JSON parser reads it, and the '
          'secret of the endpoint the delivery was sent to.',
    );
  }
  final receivedAt = now ?? clock.now();
  final clockSeconds = receivedAt.microsecondsSinceEpoch / 1e6;
  final skew = (clockSeconds - header.timestamp).abs();
  final allowed = tolerance.inMicroseconds / 1e6;
  if (skew > allowed) {
    throw WebhookSignatureException(
      WebhookSignatureReason.timestamp,
      message:
          'The delivery was signed at ${_signedAt(header.timestamp)}, ${(skew + 0.5).floor()} seconds '
          'from this clock, past the tolerance of ${_seconds(tolerance)} seconds: a delivery replayed '
          'later is refused this way, and where the clock is wrong, set it right.',
    );
  }
  // The body verified, so it is the event Mountaya signed.
  final Object? decoded;
  try {
    decoded = utf8.decoder.fuse(json.decoder).convert(body);
  } on FormatException catch (failure, stack) {
    throw ConfigurationException(
      'The body verified, and holds no webhook event: not even the envelope every event is '
      'delivered in reads.',
      cause: failure,
      causeStackTrace: stack,
    );
  }
  if (decoded is! Map<String, Object?>) {
    throw ConfigurationException(
      'The body verified, and holds no webhook event: not even the envelope every event is '
      'delivered in reads.',
    );
  }
  return decoded;
}

/// The signature of [body], signed at the `t` [header] states, under [secret], in lowercase
/// hexadecimal.
String _signature(SignatureHeader header, Uint8List body, String secret) {
  final signed = BytesBuilder(copy: false)
    ..add(utf8.encode('${header.stated}.'))
    ..add(body);
  return Hmac(
    sha256,
    utf8.encode(secret),
  ).convert(signed.takeBytes()).toString();
}

/// Whether any of [candidates] is [expected], every candidate compared, a match found early
/// included, so the time taken says neither how much of a forged signature was right nor which
/// secret of a rotation signed.
bool _verifies(List<String> candidates, String expected) {
  var verified = false;
  final wanted = utf8.encode(expected);
  for (final candidate in candidates) {
    final matches = _equalInConstantTime(utf8.encode(candidate), wanted);
    verified = matches || verified;
  }
  return verified;
}

/// Whether two signatures are the same bytes, reading every byte where they are as long.
///
/// A length is no secret: a candidate of another length is unequal at once.
bool _equalInConstantTime(List<int> candidate, List<int> expected) {
  if (candidate.length != expected.length) return false;
  var difference = 0;
  for (var i = 0; i < candidate.length; i++) {
    difference |= candidate[i] ^ expected[i];
  }
  return difference == 0;
}

String _seconds(Duration duration) {
  final micros = duration.inMicroseconds;
  if (micros % Duration.microsecondsPerSecond == 0) {
    return '${micros ~/ Duration.microsecondsPerSecond}';
  }
  return '${micros / Duration.microsecondsPerSecond}';
}

String _signedAt(int timestamp) {
  if (timestamp > _latestWrittenSeconds) return 't=$timestamp';
  final instant = DateTime.fromMillisecondsSinceEpoch(
    timestamp * 1000,
    isUtc: true,
  );
  String two(int value) => value.toString().padLeft(2, '0');
  return '${instant.year.toString().padLeft(4, '0')}-${two(instant.month)}-${two(instant.day)}'
      'T${two(instant.hour)}:${two(instant.minute)}:${two(instant.second)}.000Z';
}
