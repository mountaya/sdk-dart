import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

void main() {
  test('each kind carries the contract\'s spelling', () {
    expect(
      {
        for (final kind in [
          MapExceptionKind.layerNotFound,
          MapExceptionKind.terrainNotFound,
          MapExceptionKind.markerNotFound,
          MapExceptionKind.positionRefused,
          MapExceptionKind.numberRefused,
          MapExceptionKind.zoomBoundsRefused,
          MapExceptionKind.maxBoundsRefused,
          MapExceptionKind.fixRefused,
          MapExceptionKind.closed,
          MapExceptionKind.typeRefused,
          MapExceptionKind.overlayNotFound,
          MapExceptionKind.kindMismatch,
          MapExceptionKind.analysisNotFound,
          MapExceptionKind.noInput,
          MapExceptionKind.cancelled,
        ])
          kind.name: kind.id,
      },
      {
        'layerNotFound': 'not-found',
        'terrainNotFound': 'not-found',
        'markerNotFound': 'not-found',
        'positionRefused': 'position-refused',
        'numberRefused': 'number-refused',
        'zoomBoundsRefused': 'window-refused',
        'maxBoundsRefused': 'bounds-refused',
        'fixRefused': 'fix-refused',
        'closed': 'closed',
        'typeRefused': 'type-refused',
        'overlayNotFound': 'not-found',
        'kindMismatch': 'kind-mismatch',
        'analysisNotFound': 'not-found',
        'noInput': 'no-input',
        'cancelled': 'cancelled',
      },
    );
  });

  test(
    'the set is open: a kind a later build adds is spelled and told all the same',
    () {
      // A kind this build does not know arrives as any other value would, which a `switch` over the
      // kinds meets in its default arm.
      final later = 'styleRefused' as MapExceptionKind;
      final refusal = MapException(later, name: 'base');
      expect(later.id, 'style-refused');
      expect(later, isNot(MapExceptionKind.layerNotFound));
      expect(refusal.message, contains('"base"'));
      expect(refusal.toString(), startsWith('MapException(style-refused): '));
      expect(refusal, MapException(later, name: 'base'));
    },
  );
}
