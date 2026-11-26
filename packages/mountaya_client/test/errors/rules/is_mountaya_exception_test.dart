import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

/// A failure of another library's, declaring [name] as data.
final class _Rebuilt implements NamedException {
  const _Rebuilt(this.name);

  @override
  final String name;
}

void main() {
  test('reads the name the client\'s own failures declare', () {
    final conflict = ApiException.of(409);
    expect(isMountayaException(conflict), isTrue);
    expect(isApiException(conflict), isTrue);
    expect(isMountayaException(ConnectionException()), isTrue);
    expect(isApiException(ConnectionException()), isFalse);
  });

  test('recognises a failure of another type by the name it declares', () {
    expect(isMountayaException(const _Rebuilt('ConflictError')), isTrue);
    expect(isApiException(const _Rebuilt('ConflictError')), isTrue);
    expect(
      isMountayaException(const _Rebuilt('WebhookSignatureError')),
      isTrue,
    );
    expect(isApiException(const _Rebuilt('WebhookSignatureError')), isFalse);
  });

  test('refuses a name outside the family and a value that declares none', () {
    expect(isMountayaException(const _Rebuilt('TypeError')), isFalse);
    expect(isApiException(const _Rebuilt('ConflictErrors')), isFalse);
    expect(
      isMountayaException(const FormatException('ConflictError')),
      isFalse,
    );
    expect(isMountayaException('ConflictError'), isFalse);
    expect(isMountayaException(null), isFalse);
  });
}
