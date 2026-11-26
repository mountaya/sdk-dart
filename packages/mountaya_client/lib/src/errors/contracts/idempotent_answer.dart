import 'package:meta/meta.dart';

/// The answer a write was first given, as a 409 coded `IDEMPOTENCY_ANSWER_UNAVAILABLE` names it
/// under `extensions.metadata`: the write was made, and this is what its caller reads the resource
/// again from.
@immutable
final class IdempotentAnswer {
  /// An answer of [status], at [location], tagged [etag], each `null` where it is not stated.
  const IdempotentAnswer({this.status, this.location, this.etag});

  /// Returns what [metadata] states of the first answer, each part `null` where it states none of
  /// its type.
  factory IdempotentAnswer.of(Object? metadata) {
    if (metadata is! Map<String, Object?>) return const IdempotentAnswer();
    final status = switch (metadata['status']) {
      final int whole => whole,
      final double number
          when number == number.truncateToDouble() && number.isFinite =>
        number.toInt(),
      _ => null,
    };
    final location = metadata['location'];
    final etag = metadata['etag'];
    return IdempotentAnswer(
      status: status,
      location: location is String ? location : null,
      etag: etag is String ? etag : null,
    );
  }

  /// The status the write was first answered with.
  final int? status;

  /// The `Location` that answer carried.
  final String? location;

  /// The `ETag` that answer carried.
  final String? etag;

  @override
  bool operator ==(Object other) =>
      other is IdempotentAnswer &&
      other.status == status &&
      other.location == location &&
      other.etag == etag;

  @override
  int get hashCode => Object.hash(status, location, etag);

  @override
  String toString() =>
      'IdempotentAnswer(status: $status, location: $location, etag: $etag)';
}
