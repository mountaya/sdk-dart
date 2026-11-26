import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';

/// `transport.errors.structural`: each value is one of the runner's own types, which no
/// constructor of the client builds, carrying the case's members, answered with what the
/// published predicates read off it.
///
/// A value that declares a name, the case's `declares` or its `name`, is a [NamedException] of
/// the runner's, as code that rebuilt a failure on its own side declares one; a value that
/// declares none implements nothing of the client's. So a predicate that recognised the client's
/// own classes alone, or read the status, fails the case.
void main() {
  conformance('transport.errors.structural', (c) {
    final input = c.inputMap;
    final status = (input['status'] as num?)?.toInt();
    final errors = [
      for (final item in (input['errors'] as List<Object?>?) ?? const [])
        (item as Map<String, Object?>)['message'] as String,
    ];
    final Object value = switch ((input['declares'], input['name'])) {
      (final String declared, _) => _Declaring(declared, status, errors),
      (null, final String name) => _Declaring(name, status, errors),
      _ => _Nameless(status, errors),
    };
    expectAgrees({
      'api': isApiException(value),
      'class': isMountayaException(value)
          ? (value as NamedException).name
          : null,
      'family': isMountayaException(value),
    }, c.expect);
  });
}

/// A failure of the runner's own type, declaring [name] as data and carrying a status and the
/// messages of its entries.
final class _Declaring implements NamedException {
  _Declaring(this.name, this.status, this.errors);

  @override
  final String name;
  final int? status;
  final List<String> errors;
}

/// A failure of the runner's own type that declares no name, carrying a status and the messages
/// of its entries.
final class _Nameless implements Exception {
  _Nameless(this.status, this.errors);

  final int? status;
  final List<String> errors;
}
