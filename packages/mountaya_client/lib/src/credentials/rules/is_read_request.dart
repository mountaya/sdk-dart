import '../../transport/contracts/operation_declaration.dart';

/// The methods a request reads with, whatever its operation declares.
const Set<String> _readMethods = {'GET', 'HEAD', 'OPTIONS'};

/// Whether a request sent with [method] to an operation declaring [declaration] is a read: one its
/// operation declares a read whatever its method, as every Data API query is over its `POST`, or
/// one sent with `GET`, `HEAD` or `OPTIONS` in any letter case, ASCII's letters alone folded, so a
/// method no folding of ASCII spells as one of the three is a write (`transport.credentials`).
///
/// Every other request is a write.
bool isReadRequest(String method, CredentialDeclaration declaration) =>
    declaration.isRead || _readMethods.contains(_asciiUpperCase(method));

String _asciiUpperCase(String text) => String.fromCharCodes([
  for (final unit in text.codeUnits)
    unit >= 0x61 && unit <= 0x7a ? unit - 0x20 : unit,
]);
