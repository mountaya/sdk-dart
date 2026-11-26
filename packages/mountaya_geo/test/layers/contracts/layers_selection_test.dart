import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('compares two refusals by identity, so each is a state', () {
    final first = Exception('refused');
    final second = Exception('refused');
    expect(
      LayersSelection(overlay: 'slopes', refusal: first),
      LayersSelection(overlay: 'slopes', refusal: first),
    );
    expect(
      LayersSelection(overlay: 'slopes', refusal: first),
      isNot(LayersSelection(overlay: 'slopes', refusal: second)),
    );
  });

  test('compares enrichments in the order they were turned on', () {
    expect(
      LayersSelection(enrichments: ['hillshade', 'pois']),
      LayersSelection(enrichments: ['hillshade', 'pois']),
    );
    expect(
      LayersSelection(enrichments: ['hillshade', 'pois']),
      isNot(LayersSelection(enrichments: ['pois', 'hillshade'])),
    );
  });

  test('holds its enrichments apart from the list it was given', () {
    final given = ['hillshade'];
    final selection = LayersSelection(enrichments: given);
    given.add('pois');
    expect(selection.enrichments, ['hillshade']);
    expect(() => selection.enrichments.add('pois'), throwsUnsupportedError);
  });
}
