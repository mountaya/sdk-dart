/// The error ladder (SPEC.md section 4): every failure the client reports, one class per row of
/// `sdk/SPEC.md` section 3, under one root.
///
/// The ladder is one library, its classes in part files of it, and every class in it is `final`,
/// or `abstract final` for a level a caller never constructs, so nothing outside it extends or
/// implements one. None is `sealed`: no consumer's `switch` over them is exhaustive, and a class a
/// later contract adds breaks none. Every row of the contract's ladder is here, the admin unit's
/// `WebhookSignatureException` included, since no class of another package can extend
/// [MountayaException]: the client's barrel leaves it out, and the admin unit's publishes it.
library;

import 'package:meta/meta.dart';

import '../../generated/api_error_code.dart';
import '../../ratelimit/contracts/rate_limit_state.dart';
import '../rules/next_step.dart';
import 'error_entry.dart';
import 'idempotent_answer.dart';
import 'named_exception.dart';
import 'webhook_signature_reason.dart';

part 'api_exception.dart';
part 'authentication_exception.dart';
part 'bad_request_exception.dart';
part 'billing_exception.dart';
part 'configuration_exception.dart';
part 'conflict_exception.dart';
part 'connection_exception.dart';
part 'data_exception.dart';
part 'forbidden_exception.dart';
part 'idempotency_key_in_use_exception.dart';
part 'idempotent_answer_unavailable_exception.dart';
part 'method_not_allowed_exception.dart';
part 'not_found_exception.dart';
part 'payload_too_large_exception.dart';
part 'precondition_failed_exception.dart';
part 'rate_limit_exception.dart';
part 'selection_exception.dart';
part 'server_exception.dart';
part 'webhook_signature_exception.dart';

/// Every failure the client reports, one subclass per class of the contract's error ladder.
///
/// Catching [ApiException] catches every error the API answered, which separates a failure of the
/// API from a bug in the calling program. A caller's cancellation is never one of these: a call
/// settles with its `AbortSignal`'s own reason.
///
/// The suffix is `Exception`, one rule applied to every class (SPEC.md section 11), and [name] is
/// the contract's name each class declares as data, `PreconditionFailedError` for
/// [PreconditionFailedException], which is what a fixture names and what survives an obfuscated
/// build that renames the class.
abstract final class MountayaException implements NamedException {
  MountayaException._(
    String message, {
    String? idempotencyKey,
    this.cause,
    this.causeStackTrace,
  }) : _text = message,
       _idempotencyKey = idempotencyKey;

  final String _text;
  String? _idempotencyKey;

  /// The contract's name for the failure's class, such as `PreconditionFailedError`.
  ///
  /// A Dart caller writes `on` and `is`, which stay sound; this is what a log, a report or a
  /// conformance fixture reads.
  @override
  String get name;

  /// The failure as a developer reads it, ending on what to do next where there is a next step.
  String get message => _text;

  /// The `Idempotency-Key` the call that raised the failure sent, the caller's as given or the one
  /// the client drew, whatever the failure, or `null` where it sent none.
  ///
  /// An answer that never came, a 5xx and a refusal do not say the write was not made, so a caller
  /// sends the same call again with this key, never a new one: a new key is a second write.
  String? get idempotencyKey => _idempotencyKey;

  /// An underlying failure riding along for diagnostics, such as a `SocketException`, a
  /// `ClientException` or a `FormatException`.
  ///
  /// It is never what a caller matches on.
  final Object? cause;

  /// The stack trace of [cause], where one rides along.
  final StackTrace? causeStackTrace;

  /// The failure as a log shows it: the contract's name for its class, then its message.
  @override
  String toString() => '$name: $message';
}

/// Returns [error] carrying [key], the `Idempotency-Key` its call sent, where it sent one.
///
/// Every error a keyed call raises carries its key from the moment the key is fixed, a refusal
/// raised between two attempts among them, so the transport sets it on whatever it throws.
@internal
T carryingKey<T extends MountayaException>(T error, String? key) {
  if (key != null) error._idempotencyKey = key;
  return error;
}
