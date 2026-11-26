import 'package:meta/meta.dart';

import 'error_entry.dart';

/// What a failing answer's body carries: its entries and its `extensions.metadata`.
@immutable
final class ErrorEnvelope {
  /// An envelope of [errors] and [metadata].
  const ErrorEnvelope({
    this.errors = const [],
    this.hasErrors = false,
    this.metadata,
  });

  /// Every member of `errors` that is an entry, an object with a string `message`, in order.
  final List<ErrorEntry> errors;

  /// Whether the body carries `errors` at all and not as `null`, which on the Data API makes a
  /// success an error even where none of them is an entry.
  final bool hasErrors;

  /// `extensions.metadata` exactly as sent, or `null` where the body carries none or `null`.
  final Object? metadata;
}
