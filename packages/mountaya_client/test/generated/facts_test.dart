import 'package:mountaya_client/src/generated/facts.dart';
import 'package:mountaya_client/src/transport/contracts/operation_declaration.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart'
    show
        credentialFacts,
        declarationFacts,
        modelCredentialFacts,
        modelOperationFacts,
        modelOperationsOf,
        modelSuccessHeaders,
        readContractModel;
import 'package:test/test.dart';

/// The facts gate (SPEC.md section 3): every fact the transport reads at request time, printed
/// into each operation's declaration, compared with `sdk/model.json` operation by operation and
/// in count, the `tasks` a write triggers beside them; and every Data API operation's
/// declaration, its credential facts, its success, its document and its field tree included.
///
/// The core declares the operations the model puts in the core and no other: the admin unit's are
/// `mountaya_admin`'s, which holds them to the model the same way.
void main() {
  final model = readContractModel();
  if (model == null) {
    test(
      'facts · contract checkout',
      () => fail('the schemas checkout is absent'),
      skip: ContractCheckout.isRequired
          ? false
          : 'the schemas checkout is absent',
    );
    return;
  }

  for (final (key, surface, declared) in [
    ('rest', Surface.rest, restOperations),
    ('tiles', Surface.tiles, tileOperations),
  ]) {
    final operations = modelOperationsOf(model, key, unit: 'core');
    group(key, () {
      test('declares every operation of the core, in the model\'s order', () {
        expect(
          [for (final declaration in declared) declaration.operationId],
          [for (final operation in operations) operation['operationId']],
        );
      });
      for (final operation in operations) {
        final id = operation['operationId'] as String;
        final declaration = declared
            .where((item) => item.operationId == id)
            .firstOrNull;
        test(id, () {
          if (declaration == null) fail('no declaration for $id');
          expect(
            declarationFacts(declaration),
            modelOperationFacts(operation, surface),
          );
        });
      }
    });
  }

  group('data', () {
    final data = _map(model['data']);
    final operations = _list(data['operations']).map(_map).toList();
    test('declares every operation of the model, in its order', () {
      expect(
        [for (final declaration in dataOperations) declaration.name],
        [for (final operation in operations) operation['name']],
      );
      expect(dataFieldTrees.keys, [
        for (final operation in operations) operation['name'],
      ]);
    });
    for (final operation in operations) {
      final name = operation['name'] as String;
      final declaration = dataOperations
          .where((item) => item.name == name)
          .firstOrNull;
      test('$name · facts', () {
        if (declaration == null) fail('no declaration for $name');
        expect(declaration.inputType, operation['inputType']);
        expect(declaration.resultType, operation['resultType']);
        expect(
          declaration.timeout,
          Duration(milliseconds: (operation['timeoutMs'] as num).toInt()),
        );
        expect(
          credentialFacts(declaration.credentials),
          modelCredentialFacts(operation),
        );
        final responses = _list(
          _map(operation['success'])['responses'],
        ).map(_map).toList();
        expect(declaration.successStatuses, [
          for (final response in responses) response['status'],
        ]);
        expect({
          for (final MapEntry(:key, :value)
              in declaration.successHeaders.entries)
            '$key': value,
        }, modelSuccessHeaders(responses));
      });
      test('$name · document', () {
        if (declaration == null) fail('no declaration for $name');
        expect(declaration.document, operation['document']);
      });
      test('$name · field tree', () {
        final tree = dataFieldTrees[name];
        expect(
          _ordered(tree),
          _ordered(_selection(_list(operation['selection']))),
        );
      });
    }
  });
}

Map<String, Object?> _selection(List<Object?> fields) => {
  for (final field in fields.map(_map))
    field['name'] as String: switch (field['fields']) {
      final List<Object?> children => _selection(children),
      _ => true,
    },
};

/// [value] with every map written as a list of its entries, so the comparison holds the order.
Object? _ordered(Object? value) => switch (value) {
  final Map<Object?, Object?> map => [
    for (final MapEntry(:key, :value) in map.entries) [key, _ordered(value)],
  ],
  _ => value,
};

Map<String, Object?> _map(Object? json) => json as Map<String, Object?>;

List<Object?> _list(Object? json) => (json as List<Object?>?) ?? const [];
