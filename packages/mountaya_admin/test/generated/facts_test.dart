import 'package:mountaya_admin/src/generated/facts.dart';
import 'package:mountaya_client/mountaya_client.dart' show Surface;
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart'
    show
        declarationFacts,
        modelOperationFacts,
        modelOperationsOf,
        readContractModel;
import 'package:test/test.dart';

/// The facts gate of the admin unit (SPEC.md section 3): every fact the transport reads at request
/// time, printed into each declaration the unit prints, compared with `sdk/model.json` operation
/// by operation and in count, the `tasks` a write triggers beside them.
///
/// The unit declares the operations the model puts in it and no other, every one of the `admin`
/// group.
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

  final operations = modelOperationsOf(model, 'rest', unit: 'admin');
  group('rest', () {
    test(
      'declares every operation of the admin unit, in the model\'s order',
      () {
        expect(operations, isNotEmpty);
        expect(
          [for (final declaration in restOperations) declaration.operationId],
          [for (final operation in operations) operation['operationId']],
        );
      },
    );

    test('every operation it declares is of the admin group', () {
      expect([
        for (final operation in operations)
          if (!'${operation['namespace']}'.startsWith('admin.'))
            operation['operationId'],
      ], isEmpty);
    });

    for (final operation in operations) {
      final id = operation['operationId'] as String;
      final declaration = restOperations
          .where((item) => item.operationId == id)
          .firstOrNull;
      test(id, () {
        if (declaration == null) fail('no declaration for $id');
        expect(
          declarationFacts(declaration),
          modelOperationFacts(operation, Surface.rest),
        );
      });
    }
  });
}
