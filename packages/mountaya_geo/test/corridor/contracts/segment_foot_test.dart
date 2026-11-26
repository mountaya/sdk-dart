import 'package:mountaya_geo/src/corridor/contracts/segment_foot.dart';
import 'package:test/test.dart';

void main() {
  test('a foot on no segment yet stands at no distance a walk would keep', () {
    final foot = SegmentFoot();
    expect(foot.distance, double.infinity);
    expect(foot.fraction, 0);
    expect(foot.toString(), 'SegmentFoot(distance: Infinity, fraction: 0.0)');
  });
}
