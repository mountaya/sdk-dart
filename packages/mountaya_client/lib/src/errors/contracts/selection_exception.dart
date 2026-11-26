part of 'mountaya_exception.dart';

/// A field selection the operation's field tree does not allow, refused at the call rather than by
/// the server.
///
/// Its message names the field by its [path] and then says what is wrong with it.
final class SelectionException extends MountayaException {
  /// A refusal of the field at [path] saying [reason].
  SelectionException(this.path, {required String reason})
    : super._(path.isEmpty ? reason : '`${path.join('.')}`: $reason');

  /// The field the selection got wrong, named from the operation's result down, or empty where
  /// the selection as a whole is wrong.
  final List<String> path;

  @override
  String get name => 'SelectionError';
}
