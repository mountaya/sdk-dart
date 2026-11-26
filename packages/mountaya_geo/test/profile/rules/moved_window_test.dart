import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  const held = ProfileRange(from: 2000, to: 6000);

  test('an end dragged moves alone, and past its partner swaps the two', () {
    expect(
      movedWindow(
        held,
        ProfileWindowPart.start,
        grabbedAt: 2000,
        at: 1000,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 1000, to: 6000),
    );
    expect(
      movedWindow(
        held,
        ProfileWindowPart.end,
        grabbedAt: 6000,
        at: 500,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 500, to: 2000),
    );
  });

  test('the window dragged whole keeps its span and stays inside', () {
    expect(
      movedWindow(
        held,
        ProfileWindowPart.whole,
        grabbedAt: 4000,
        at: 5000,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 3000, to: 7000),
    );
    expect(
      movedWindow(
        held,
        ProfileWindowPart.whole,
        grabbedAt: 4000,
        at: 20000,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 6000, to: 10000),
    );
    expect(
      movedWindow(
        held,
        ProfileWindowPart.whole,
        grabbedAt: 4000,
        at: -9000,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 0, to: 4000),
    );
  });
}
