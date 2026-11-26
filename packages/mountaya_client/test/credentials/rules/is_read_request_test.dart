import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/credentials/rules/is_read_request.dart';
import 'package:test/test.dart';

void main() {
  const declaresNothing = CredentialDeclaration();

  test('GET, HEAD and OPTIONS are reads in any letter case of ASCII', () {
    for (final method in ['GET', 'get', 'Get', 'HEAD', 'head', 'OPTIONS']) {
      expect(isReadRequest(method, declaresNothing), isTrue, reason: method);
    }
    expect(isReadRequest('oPtIoNs', declaresNothing), isTrue);
  });

  test('every other method is a write', () {
    for (final method in ['POST', 'post', 'PUT', 'PATCH', 'DELETE', 'TRACE']) {
      expect(isReadRequest(method, declaresNothing), isFalse, reason: method);
    }
  });

  test('a letter outside ASCII that folds to one of the three spells none', () {
    // U+0131, a dotless i, and U+017F, a long s, each upper-case to an ASCII letter under
    // Unicode's folding, which a method is not read by.
    expect(isReadRequest('optıons', declaresNothing), isFalse);
    expect(isReadRequest('optionſ', declaresNothing), isFalse);
  });

  test('an operation declared a read is one whatever its method', () {
    const declaredRead = CredentialDeclaration(isRead: true);
    expect(isReadRequest('POST', declaredRead), isTrue);
    expect(isReadRequest('DELETE', declaredRead), isTrue);
  });
}
