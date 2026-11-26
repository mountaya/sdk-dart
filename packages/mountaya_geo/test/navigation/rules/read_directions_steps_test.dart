import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// CONTRACT-GAPS, `geo.navigation.steps`: the Data API's members are nullable
/// by selection, and the fixture states every one.
void main() {
  test('a step that states no range refuses its list', () {
    for (final steps in [
      [
        const data_schema.DirectionsStep(
          toIndex: 1,
          type: data_schema.ManeuverType.depart,
        ),
      ],
      [
        const data_schema.DirectionsStep(
          fromIndex: 0,
          type: data_schema.ManeuverType.depart,
        ),
      ],
    ]) {
      expect(
        readDirectionsSteps(steps, coordinateCount: 2),
        const NavigationStepsReading(refused: true, steps: []),
      );
    }
  });

  test('a step that states no type is unknown, and a figure it does not '
      'state is none', () {
    final reading = readDirectionsSteps(const [
      data_schema.DirectionsStep(fromIndex: 0, toIndex: 1),
    ], coordinateCount: 2);

    expect(reading.refused, isFalse);
    expect(
      reading.steps.single,
      const NavigationStep(
        fromIndex: 0,
        toIndex: 1,
        maneuver: rest_schema.ManeuverType.unknown,
      ),
    );
  });

  test('a maneuver is matched exactly, its letter case included', () {
    for (final type in ['Turn_Left', 'turn_left', 'TURN-LEFT', ' TURN_LEFT']) {
      expect(
        readDirectionsSteps([
          data_schema.DirectionsStep(
            fromIndex: 0,
            toIndex: 1,
            type: data_schema.ManeuverType(type),
          ),
        ], coordinateCount: 2).steps.single.maneuver,
        rest_schema.ManeuverType.unknown,
        reason: type,
      );
    }
    expect(
      readItineraryDirectionsSteps([
        const rest_schema.ItineraryDirectionsStep(
          distance: 0,
          duration: 0,
          exit_number: null,
          from_index: 0,
          name: '',
          to_index: 1,
          type: rest_schema.ManeuverType('Turn-Left'),
        ),
      ], coordinateCount: 2).steps.single.maneuver,
      rest_schema.ManeuverType.unknown,
    );
  });

  test('a spelling canonically equivalent to a member is unknown, as code '
      'units are compared', () {
    // KEEP_LEFT written with the Kelvin sign, U+212A.
    expect(
      readDirectionsSteps([
        const data_schema.DirectionsStep(
          fromIndex: 0,
          toIndex: 1,
          type: data_schema.ManeuverType('KEEP_LEFT'),
        ),
      ], coordinateCount: 2).steps.single.maneuver,
      rest_schema.ManeuverType.unknown,
    );
  });

  test('a name of white space is kept as written, and only the empty name '
      'and the dash are no name', () {
    NavigationStep read(String? name) => readDirectionsSteps([
      data_schema.DirectionsStep(fromIndex: 0, toIndex: 1, name: name),
    ], coordinateCount: 2).steps.single;

    expect(read(' ').name, ' ');
    expect(read(' - ').name, ' - ');
    expect(read('--').name, '--');
    expect(read('-').name, isNull);
    expect(read('').name, isNull);
    expect(read(null).name, isNull);
  });

  test('every member of the contract\'s set reads as its REST member', () {
    const pairs = {
      'CONTINUE': 'continue',
      'DEPART': 'depart',
      'ENTER_ROUNDABOUT': 'enter-roundabout',
      'EXIT_ROUNDABOUT': 'exit-roundabout',
      'GOAL': 'goal',
      'KEEP_LEFT': 'keep-left',
      'KEEP_RIGHT': 'keep-right',
      'SHARP_LEFT': 'sharp-left',
      'SHARP_RIGHT': 'sharp-right',
      'SLIGHT_LEFT': 'slight-left',
      'SLIGHT_RIGHT': 'slight-right',
      'TURN_LEFT': 'turn-left',
      'TURN_RIGHT': 'turn-right',
      'UNKNOWN': 'unknown',
      'UTURN': 'uturn',
    };
    for (final MapEntry(key: data, value: rest) in pairs.entries) {
      expect(
        readDirectionsSteps([
          data_schema.DirectionsStep(
            fromIndex: 0,
            toIndex: 1,
            type: data_schema.ManeuverType(data),
          ),
        ], coordinateCount: 2).steps.single.maneuver.value,
        rest,
      );
    }
  });
}
