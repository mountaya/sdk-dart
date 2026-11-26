import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a copied pair is the latitude then the longitude, signed only where '
      'it rounds to a value', () {
    expect(readoutCopy([-0.1276, 51.5072]), '51.50720, -0.12760');
    expect(readoutCopy([-0.000001, -0.000004]), '0.00000, 0.00000');
    expect(readoutCopy([179.999999, -89.999996]), '-90.00000, 180.00000');
    expect(readoutCopy([6.8652]), '');
  });

  test('a raster overlay states neither its band nor its moment', () {
    final rows = readoutRows(
      position: [6.8652, 45.9237],
      zoom: 14,
      overlay: const ReadoutOverlay(
        slug: 'steepness',
        name: 'Slope',
        vector: false,
      ),
      bandMin: 1,
      bandMax: 2,
      instant: DateTime.utc(2026, 3, 14),
    );
    expect(rows.map((row) => row.row), ['coordinates']);
  });
}
