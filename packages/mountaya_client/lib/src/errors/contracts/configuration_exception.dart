part of 'mountaya_exception.dart';

/// A client or a call set up wrong, refused before any request left the process: a credential with
/// the wrong prefix, one the operation does not take, a key or a tag no header carries.
///
/// The server would answer most of these with a 401 or a 400 that names no rule. The local refusal
/// names it, and its [message] says what is wrong and what would be right. [cause] is what made the
/// refusal where something beneath it failed, such as the failed mint of a session token an
/// operation requires.
final class ConfigurationException extends MountayaException {
  /// A refusal saying [message].
  ConfigurationException(
    super.message, {
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super._();

  @override
  String get name => 'ConfigurationError';
}
