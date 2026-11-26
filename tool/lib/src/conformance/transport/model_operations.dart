/// Operation declarations read from the contract's `sdk/model.json`, for the runners whose fixture
/// names a real operation and whose printed declaration this test does not depend on.
library;

import 'dart:convert';
import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/contract_checkout.dart';

Map<String, Object?>? _model;

Map<String, Object?> _read() {
  final checkout = ContractCheckout.locate();
  if (checkout == null) throw StateError('the schemas checkout is absent');
  return _model ??= jsonDecode(
    File('${checkout.sdk}/model.json').readAsStringSync(),
  ) as Map<String, Object?>;
}

/// The declaration of the REST or Tile operation [operationId], as the model states it.
OperationDeclaration modelOperation(String operationId) {
  final model = _read();
  for (final (surfaceName, surface) in [
    ('rest', Surface.rest),
    ('tiles', Surface.tiles),
  ]) {
    final section = model[surfaceName] as Map<String, Object?>;
    for (final item in section['operations'] as List<Object?>) {
      final operation = item as Map<String, Object?>;
      if (operation['operationId'] != operationId) continue;
      final success = operation['success'] as Map<String, Object?>;
      final pagination = operation['pagination'] as Map<String, Object?>?;
      return OperationDeclaration(
        surface: surface,
        operationId: operationId,
        method: operation['method'] as String,
        path: operation['path'] as String,
        idempotent: operation['idempotent'] as bool,
        timeout: switch (operation['timeoutMs']) {
          final num milliseconds => Duration(
            milliseconds: milliseconds.toInt(),
          ),
          _ => null,
        },
        credentials: _credentials(operation),
        declaresIdempotencyKey: operation['idempotencyKey'] as bool,
        isConditional: operation['conditional'] as bool,
        pagination: pagination == null
            ? null
            : PaginationDeclaration(
                sort: [
                  for (final sort in pagination['sort'] as List<Object?>)
                    sort as String,
                ],
                defaultSort: pagination['defaultSort'] as String?,
              ),
        success: switch (success['kind']) {
          'event-stream' => SuccessKind.eventStream,
          'binary' => SuccessKind.binary,
          _ => SuccessKind.envelope,
        },
      );
    }
  }
  throw StateError('the model names no operation $operationId');
}

/// The credential facts [operation] declares, as the model states them.
CredentialDeclaration _credentials(Map<String, Object?> operation) {
  final credentials = operation['credentials'] as Map<String, Object?>;
  return CredentialDeclaration(
    actingUser: ActingUser.values.byName(credentials['actingUser'] as String),
    acceptsShareToken: credentials['acceptsShareToken'] as bool,
    requiresSession: credentials['requiresSession'] as bool,
    requiresSecretKey: credentials['requiresSecretKey'] as bool,
    takesNoCredential: credentials['takesNoCredential'] as bool,
    pendingInvitee: credentials['pendingInvitee'] as bool,
  );
}

/// The Data API operation [name], as the model states it, its field tree [selection] and its
/// input's type [inputType] where each is given and the model's otherwise.
DataOperation modelDataOperation(
  String name, {
  FieldSelection? selection,
  String? inputType,
}) {
  final operation = _dataOperation(name);
  final success = operation['success'] as Map<String, Object?>;
  return DataOperation(
    name: name,
    inputType: inputType ?? operation['inputType'] as String,
    resultType: operation['resultType'] as String,
    timeout: Duration(milliseconds: (operation['timeoutMs'] as num).toInt()),
    credentials: _credentials(operation),
    successStatuses: [
      for (final response in success['responses'] as List<Object?>)
        ((response as Map<String, Object?>)['status'] as num).toInt(),
    ],
    document: operation['document'] as String,
    selection: selection ?? modelFieldTree(name),
  );
}

/// The full field tree of the Data API operation [name], in the SDL's order.
FieldSelection modelFieldTree(String name) =>
    fieldTree(_dataOperation(name)['selection'] as List<Object?>);

/// The field tree [fields] writes as `sdk/model.json` writes an operation's `selection`: an array
/// of fields in the tree's order, each its `name` and, where it holds fields, its `fields`.
///
/// A fixture writes a tree the same way, so its order is read off the array and never off a JSON
/// object's keys.
FieldSelection fieldTree(List<Object?> fields) => _tree(fields);

Map<String, Object?> _dataOperation(String name) {
  final data = _read()['data'] as Map<String, Object?>;
  for (final item in data['operations'] as List<Object?>) {
    final operation = item as Map<String, Object?>;
    if (operation['name'] == name) return operation;
  }
  throw StateError('the model names no Data API operation $name');
}

FieldSelection _tree(List<Object?> fields) => {
  for (final item in fields)
    (item as Map<String, Object?>)['name'] as String: switch (item['fields']) {
      final List<Object?> beneath => _tree(beneath),
      _ => true,
    },
};
