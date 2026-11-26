import 'package:mountaya_client/mountaya_client.dart';
// ignore: implementation_imports
import 'package:mountaya_client/src/transport/engines/mountaya.dart'
    show ClientUnitReads;

import '../../generated/accessors/admin.dart';

/// The admin unit's operations on a client: importing `package:mountaya_admin/mountaya_admin.dart`
/// is the whole of what a call into the unit asks (SPEC.md section 3).
///
/// ```dart
/// final server = Mountaya(credential: SecretCredential('sk_live_…'));
/// final session = await server.admin.sessions.postSession(
///   body: admin_schema.SessionCreateParams(publishable_key: 'pk_live_…'),
/// );
/// ```
///
/// Every operation is called through the very client it is read on, so it carries that client's
/// credential, language and `X-Mountaya-Client`, and is held to its retries, budgets, error ladder
/// and `onResponse`, as a call of the core is. The core declares no `admin` of its own, so an app
/// that never imports this unit links none of it.
extension ClientAdmin on Mountaya {
  /// The Map Studio API's `admin` operations, one getter to a resource:
  /// `client.admin.organizations`, `client.admin.sessions`, `client.admin.webhooks`.
  Admin get admin => adminOf(operationCaller);
}
