/// The facts the transport reads at request time, as a printed declaration states them and as the
/// contract's `sdk/model.json` states them, written alike so a test compares the two: the facts
/// gate of each unit of the client (SPEC.md section 3).
library;

import 'dart:convert';
import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/contract_checkout.dart';

/// The model the checkout carries, decoded, or `null` where no checkout is found.
Map<String, Object?>? readContractModel() {
  final checkout = ContractCheckout.locate();
  if (checkout == null) return null;
  return jsonDecode(File('${checkout.sdk}/model.json').readAsStringSync())
      as Map<String, Object?>;
}

/// The operations [model] lists for the surface keyed [surface], `rest` or `tiles`, in the
/// model's order, those of [unit] alone where it is given, `core` or `admin`.
List<Map<String, Object?>> modelOperationsOf(
  Map<String, Object?> model,
  String surface, {
  String? unit,
}) => [
  for (final operation in _list(_map(model[surface])['operations']).map(_map))
    if (unit == null || operation['unit'] == unit) operation,
];

/// Every fact [declaration] states, keyed as [modelOperationFacts] keys the model's.
Map<String, Object?> declarationFacts(OperationDeclaration declaration) => {
  'surface': declaration.surface.name,
  'operationId': declaration.operationId,
  'method': declaration.method,
  'path': declaration.path,
  'idempotent': declaration.idempotent,
  'timeout': declaration.timeout,
  'credentials': credentialFacts(declaration.credentials),
  'idempotencyKey': declaration.declaresIdempotencyKey,
  'conditional': declaration.isConditional,
  'pagination': switch (declaration.pagination) {
    final pagination? => {
      'sort': pagination.sort,
      'defaultSort': pagination.defaultSort,
    },
    null => null,
  },
  'success': declaration.success.name,
  'successStatuses': declaration.successStatuses,
  'successHeaders': {
    for (final MapEntry(:key, :value) in declaration.successHeaders.entries)
      '$key': value,
  },
  'errorStatuses': declaration.errorStatuses,
  'tasks': declaration.tasks,
};

/// Every fact the model states of [operation], an operation of [surface].
Map<String, Object?> modelOperationFacts(
  Map<String, Object?> operation,
  Surface surface,
) {
  final success = _map(operation['success']);
  final responses = _list(success['responses']).map(_map).toList();
  final pagination = operation['pagination'];
  final timeout = operation['timeoutMs'];
  return {
    'surface': surface.name,
    'operationId': operation['operationId'],
    'method': operation['method'],
    'path': operation['path'],
    'idempotent': operation['idempotent'],
    'timeout': timeout == null
        ? null
        : Duration(milliseconds: (timeout as num).toInt()),
    'credentials': modelCredentialFacts(operation),
    'idempotencyKey': operation['idempotencyKey'] ?? false,
    'conditional': operation['conditional'] ?? false,
    'pagination': switch (pagination) {
      final Map<String, Object?> map => {
        'sort': map['sort'],
        'defaultSort': map['defaultSort'],
      },
      _ => null,
    },
    'success': switch (success['kind']) {
      'event-stream' => 'eventStream',
      final kind => kind,
    },
    'successStatuses': [for (final response in responses) response['status']],
    'successHeaders': modelSuccessHeaders(responses),
    'errorStatuses': [
      for (final error in _list(operation['errors'])) _map(error)['status'],
    ],
    'tasks': operation['tasks'] ?? const <Object?>[],
  };
}

/// The six credential facts [credentials] states.
Map<String, Object?> credentialFacts(CredentialDeclaration credentials) => {
  'actingUser': credentials.actingUser.name,
  'acceptsShareToken': credentials.acceptsShareToken,
  'requiresSession': credentials.requiresSession,
  'requiresSecretKey': credentials.requiresSecretKey,
  'takesNoCredential': credentials.takesNoCredential,
  'pendingInvitee': credentials.pendingInvitee,
};

/// The credential facts [operation] declares, a REST, Tile or Data API operation's alike.
Map<String, Object?> modelCredentialFacts(Map<String, Object?> operation) {
  final credentials = _map(operation['credentials']);
  return {
    for (final fact in [
      'actingUser',
      'acceptsShareToken',
      'requiresSession',
      'requiresSecretKey',
      'takesNoCredential',
      'pendingInvitee',
    ])
      fact: credentials[fact],
  };
}

/// The headers each of [responses] declares, by name, keyed by its status.
Map<String, Object?> modelSuccessHeaders(
  List<Map<String, Object?>> responses,
) => {
  for (final response in responses)
    '${response['status']}': [
      for (final header in _list(response['headers'])) _map(header)['name'],
    ],
};

Map<String, Object?> _map(Object? json) => json as Map<String, Object?>;

List<Object?> _list(Object? json) => (json as List<Object?>?) ?? const [];
