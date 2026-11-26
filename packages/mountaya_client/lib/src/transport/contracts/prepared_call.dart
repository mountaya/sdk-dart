import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../../abort/contracts/abort_signal.dart';
import '../../retry/contracts/retry_policy.dart';
import 'operation_declaration.dart';

/// What every attempt of one call sends the same, fixed before the first attempt: the address,
/// the headers beside the credential's, the body, the key, the tag and the budgets.
@immutable
final class PreparedCall {
  /// A call as the transport checked and fixed it.
  const PreparedCall({
    required this.operation,
    required this.url,
    required this.headers,
    required this.body,
    required this.idempotencyKey,
    required this.ifMatch,
    required this.policy,
    required this.waitBudget,
    required this.attemptBudget,
    required this.signal,
  });

  /// What the operation declares.
  final OperationDeclaration operation;

  /// The address every attempt goes to.
  final Uri url;

  /// What the call carries beside the credential's: `Accept`, `Content-Type` and the caller's own.
  final Map<String, String> headers;

  /// The body's bytes, encoded once before the first attempt, or `null` for none.
  final Uint8List? body;

  /// The key every attempt sends, or `null` where the call sends none.
  final String? idempotencyKey;

  /// The tag every attempt sends, or `null` where the call sends none.
  final String? ifMatch;

  /// The call's retry policy.
  final RetryPolicy policy;

  /// The budget every wait of the call comes out of.
  final Duration waitBudget;

  /// Each attempt's time budget.
  final Duration attemptBudget;

  /// The caller's signal, or `null` where it gave none.
  final AbortSignal? signal;
}
