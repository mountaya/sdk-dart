import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/rules/naming.dart';
import 'package:mountaya_tool/src/gates/rules/published_names.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

const _geo = 'packages/mountaya_geo';
const _elements = 'packages/mountaya_elements_flutter';

Workspace _workspace(Map<String, String> files) => fakeWorkspace({
  _geo: purePubspec('mountaya_geo'),
  _elements: flutterPubspec(
    'mountaya_elements_flutter',
    dependencies: ['mountaya_geo'],
  ),
}, files);

List<String> _findings(
  Workspace workspace, {
  Map<String, String> exemptions = const {},
}) {
  final report = _report(workspace, exemptions: exemptions);
  return [for (final finding in report.findings) finding.toString()];
}

GateReport _report(
  Workspace workspace, {
  Map<String, String> exemptions = const {},
}) => checkNaming(
  workspace,
  NamingContext(
    published: {
      for (final member in workspace.packages)
        member.name: PublishedNames.read(member.name, member.directory),
    },
    flutterWidgetNames: const {'Text', 'Icon'},
    coreNames: const {'Exception', 'Duration'},
  ),
  exemptions: exemptions,
);

void main() {
  test('refuses the prefix, a vague suffix, a null object, an acronym and an engine synonym', () {
    final workspace = _workspace({
      '$_geo/lib/mountaya_geo.dart': "export 'src/a/a.dart';",
      '$_geo/lib/src/a/a.dart':
          "export 'rules/a.dart' show MountayaCamera, FormatUtils;",
      '$_geo/lib/src/a/rules/a.dart':
          'class MountayaCamera {}\nclass FormatUtils {}\nclass NoopClock {}\nclass HTTPReader {}\n'
          'class MapInertSurface {}\nint MAX_ZOOM = 1;\nint loadHTTPURL() => 0;',
      '$_geo/lib/src/a/engines/search_manager.dart': 'class SearchManager {}',
    });
    final findings = _findings(workspace);
    expect(
      findings,
      contains(contains('`MountayaCamera` leads with `Mountaya`')),
    );
    expect(findings, contains(contains('`FormatUtils` ends in `Utils`')));
    expect(findings, contains(contains('`NoopClock` leads with `Noop`')));
    expect(
      findings,
      contains(contains('`HTTPReader` spells the acronym `HTTP`')),
    );
    expect(
      findings,
      contains(contains('`MapInertSurface` carries `Inert` inside it')),
    );
    expect(findings, contains(contains('`MAX_ZOOM` is SCREAMING_CASE')));
    expect(
      findings,
      contains(contains('`loadHTTPURL` spells the acronym `HTTPURL`')),
    );
    expect(findings, contains(contains('`SearchManager` ends in `Manager`')));
  });

  test('holds a published handler to the closed verbs, and lets a domain verb through', () {
    final workspace = _workspace({
      '$_elements/lib/mountaya_elements_flutter.dart':
          "export 'src/map/map.dart';",
      '$_elements/lib/src/map/map.dart':
          "export 'widgets/zoom_control.dart' show ZoomControl;",
      '$_elements/lib/src/map/widgets/zoom_control.dart': '''
class ZoomControl extends StatelessWidget {
  const ZoomControl({this.onZoomInTap, this.onClick, this.onCameraChange, this.onMerge, this.onTheThing});
  final void Function()? onZoomInTap;
  final void Function()? onClick;
  final void Function()? onCameraChange;
  final void Function()? onMerge;
  final void Function()? onTheThing;
}
''',
    });
    final findings = _findings(workspace);
    expect(findings, isNot(contains(contains('`onZoomInTap`'))));
    expect(findings, isNot(contains(contains('`onMerge`'))));
    expect(
      findings,
      contains(contains('`onClick` uses `Click`, a synonym of `Tap`')),
    );
    expect(
      findings,
      contains(
        contains('`onCameraChange` uses `Change`, a synonym of `Changed`'),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          '`onTheThing` is a handler whose verb is outside the closed set',
        ),
      ),
    );
  });

  test('holds a widget to its subject, its controlled pairs, the accessor and the shadowed names', () {
    final workspace = _workspace({
      '$_geo/lib/mountaya_geo.dart': "export 'src/a/a.dart';",
      '$_geo/lib/src/a/a.dart':
          "export 'contracts/itinerary.dart' show Itinerary;",
      '$_geo/lib/src/a/contracts/itinerary.dart': 'class Itinerary {}',
      '$_elements/lib/mountaya_elements_flutter.dart': "export 'src/b/b.dart';",
      '$_elements/lib/src/b/b.dart': "export 'widgets/w.dart' show ItineraryProfile, ItineraryTable, ScrubBar, Text, Scope, ElevationWidget;",
      '$_elements/lib/src/b/widgets/w.dart': '''
class ItineraryProfile extends StatelessWidget {
  const ItineraryProfile({required this.itinerary});
  final Itinerary itinerary;
}
class ItineraryTable extends StatelessWidget {
  const ItineraryTable({required this.rows});
  final List<int> rows;
}
class ScrubBar extends StatefulWidget {
  const ScrubBar({required this.position, this.onPositionChanged});
  final double position;
  final ValueChanged<int>? onPositionChanged;
}
class Text extends StatelessWidget {}
class ElevationWidget extends StatelessWidget {}
class Scope extends InheritedWidget {
  static Scope of(BuildContext context) => throw 0;
}
''',
    });
    final findings = _findings(workspace);
    expect(findings, isNot(contains(contains('`ItineraryProfile` claims'))));
    expect(
      findings,
      contains(contains('`ItineraryTable` claims the subject `Itinerary`')),
    );
    expect(
      findings,
      contains(
        contains(
          'pairs `position` (`double`) with `onPositionChanged` emitting `int`',
        ),
      ),
    );
    expect(findings, contains(contains('`Text` shadows `Text`')));
    expect(findings, contains(contains('`ElevationWidget` ends in `Widget`')));
    expect(
      findings,
      contains(contains('`Scope` publishes an accessor over a BuildContext')),
    );
  });

  test('counts the exemptions it used, prints their sentences, and refuses a stale one', () {
    final workspace = _workspace({
      '$_geo/lib/mountaya_geo.dart': "export 'src/a/a.dart';",
      '$_geo/lib/src/a/a.dart':
          "export 'contracts/mountaya_exception.dart' show MountayaException;",
      '$_geo/lib/src/a/contracts/mountaya_exception.dart':
          'class MountayaException implements Exception {}',
    });
    final report = _report(
      workspace,
      exemptions: const {'MountayaException': 'because', 'onGone': 'stale'},
    );
    expect(report.checked, endsWith('1 exempt'));
    expect(report.notes, contains('exempt `MountayaException`: because'));
    expect(
      [for (final finding in report.findings) '$finding'],
      [contains('the exemption `onGone` names nothing')],
    );
  });
}
