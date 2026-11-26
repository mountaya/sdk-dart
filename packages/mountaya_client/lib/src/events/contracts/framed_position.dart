part of 'framed.dart';

/// A record that carried an `id:` and no data, which moves the position a reopen resumes from
/// without handing anything on.
@immutable
final class FramedPosition extends Framed {
  /// A position of [id].
  const FramedPosition(this.id);

  /// The position.
  final String id;
}
