import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/engines/map_engine.dart';
import '../contracts/map_corner.dart';
import '../contracts/map_panel.dart';
import '../rules/control_stack_origin.dart';
import '../rules/scope_word.dart';
import 'compass_control.dart';
import 'control_chip.dart';
import 'control_stack.dart';
import 'geolocate_control.dart';
import 'layers_panel.dart';
import 'map_space_builder.dart';
import 'mountaya_scope.dart';
import 'panel_toggle.dart';
import 'poi_panel.dart';
import 'preferences_panel.dart';
import 'zoom_control.dart';

/// The room between the stack and the map's edges, in logical pixels.
const double _inset = 10;

/// The room between two controls of the stack, in logical pixels.
const double _gap = 8;

/// A map's floating control stack, laid over the map in one of its corners, top
/// right unless the app names another. The corner is the one the reader sees,
/// left and right whatever way the text runs, so `MapCorner.topRight` is the
/// visual top right in a right-to-left layout too, and the watermark, which
/// the map draws at the visual top left of its safe area in every direction,
/// stands in the corner the default stack leaves free.
///
/// The stack and its panels keep to the map's safe area, the part the device
/// leaves visible, so a stack in any corner of a map drawn full bleed stands
/// clear of the status bar, a cutout and the home indicator, and none of them
/// lays over the watermark's frame, which the map draws in the top-left
/// corner of its safe area: a stack that would, in whichever corner, moves
/// clear of it by the smallest move, keeping the room from it it keeps from
/// the safe area's edges, so a top-left stack starts below the frame, and a
/// panel opens beside its toggle and stands below the frame where it would
/// reach over it. The frame is held from the map's first draw, while the read
/// of its organization is waiting too, so nothing moves as the mark lands, and
/// is released once the read answers that the organization holds white label
/// (`isWatermarkKeptClear`).
///
/// The map's safe area and the frame are the map's own: the rect the view
/// drawing [map] laid it out at and its safe area, which the view tells its
/// engine, read into the box the stack is laid out in, so a stack laid over
/// more than the map, a header above it among it, stands in the map's corner
/// and clear of the mark where the map draws it, and the map's edge cuts what
/// cannot stand whole inside it. A stack given no map, or one whose map no
/// view draws yet, holds the frame as a waiting read does, measured from the
/// top-left corner of the safe area of the box it is laid out in.
///
/// From the top it reads: the zoom pair; the layers, points-of-interest and
/// preferences toggles as one group; the app's own controls, [children];
/// geolocate; the compass.
///
/// Each flag has a fixed default, which a flag the app leaves out takes: the
/// zoom pair, the compass, the layers toggle and the preferences toggle
/// stand, and the locate control, the points-of-interest toggle and the
/// layers panel's time are offered only where the app turns them on, the set
/// a new organization's embed shows. Nothing is read from the map's
/// organization, so what the stack shows is read off the app's code. The
/// preferences panel's set starts at the SDK's default units in the scope's
/// language where the app holds none.
///
/// ```dart
/// Stack(children: [
///   MapView(engine: map),
///   MapControls(
///     map: map,
///     geolocate: true,
///     children: [DownloadControl(onTap: export)],
///   ),
/// ])
/// ```
///
/// Each control drives [map]; an app that wants a handler of its own in
/// place of a default composes the controls itself, `ZoomControl`,
/// `CompassControl`, `GeolocateControl` and `PanelControl`, each taking its
/// own; an action control, `DownloadControl` or `DirectionsControl`, drives
/// only its handler. [enabled] false shuts every control under it, the app's
/// own among them.
///
/// A toggle opens its panel in place of any other, so one panel is open at a
/// time, the app's own panel controls among [children] included. [openPanel]
/// is the panel open, which the stack holds itself from it, telling each
/// change the stack makes to [onOpenPanelChanged]; a panel the app hands is
/// not told back. The layers toggle opens a `LayersPanel` over a selection the
/// stack holds for the map, which reads the layers catalogue only while the
/// toggle stands, and is handed the map again only where the map or the
/// toggle changes, so a rebuild asks nothing of the catalogue; its cards show
/// the pictures [thumbnail] hands, and its time section stands where
/// [offersTime] offers the time; the
/// points-of-interest toggle a `PoiPanel` of the map's concepts; and the
/// preferences toggle a `PreferencesPanel` over [unitPreferences], each press
/// handed to [onUnitPreferencesChanged], or, where the app hands none, over a
/// set the stack holds itself, in the scope's language. A language pressed
/// relabels the map either way.
///
/// Its words and its glyphs are the scope's, each word replaced by [strings]
/// where it names the word's path, and its colours the scope's tokens, read
/// under the colour scheme in force.
final class MapControls extends StatefulWidget {
  /// The stack over [map], showing the controls each flag turns on and
  /// [children] among them, in [corner].
  const MapControls({
    super.key,
    this.map,
    this.zoom = true,
    this.compass = true,
    this.geolocate = false,
    this.layers = true,
    this.thumbnail,
    this.offersTime = false,
    this.pois = false,
    this.preferences = true,
    this.corner = MapCorner.topRight,
    this.openPanel,
    this.onOpenPanelChanged,
    this.unitPreferences,
    this.onUnitPreferencesChanged,
    this.enabled = true,
    this.strings,
    this.children = const [],
  });

  /// The map the controls drive, or `null` for none.
  final MapEngine? map;

  /// Whether the zoom pair stands, true unless the app turns it off.
  final bool zoom;

  /// Whether the compass stands, true unless the app turns it off.
  final bool compass;

  /// Whether the locate control stands, false unless the app turns it on.
  final bool geolocate;

  /// Whether the layers toggle stands, true unless the app turns it off.
  final bool layers;

  /// The picture a card of the layers panel shows for an entry, by the choice
  /// its section makes and its slug, or `null` for its name alone, as
  /// `LayersPanel.thumbnail` reads it.
  final ImageProvider<Object>? Function(LayersPanelChoice choice, String slug)?
  thumbnail;

  /// Whether the layers panel offers the time, its slider pinning the moment
  /// the map's time-aware overlays show, as `LayersPanel.offersTime` reads it,
  /// false unless the app turns it on.
  final bool offersTime;

  /// Whether the points-of-interest toggle stands, false unless the app turns
  /// it on.
  final bool pois;

  /// Whether the preferences toggle stands, true unless the app turns it off.
  final bool preferences;

  /// The corner of the map the stack sits in.
  final MapCorner corner;

  /// The panel open, which the app may hand to open one itself, `null` for
  /// none.
  final MapPanel? openPanel;

  /// Called with the panel open each time the stack changes it, `null` once
  /// none is; a panel the app hands in [openPanel] is not handed back.
  final ValueChanged<MapPanel?>? onOpenPanelChanged;

  /// The set the preferences panel edits, where the app holds one.
  final UnitPreferences? unitPreferences;

  /// Called with the set each press on the preferences panel asks for.
  final ValueChanged<UnitPreferences>? onUnitPreferencesChanged;

  /// Whether any control under the stack may be pressed.
  final bool enabled;

  /// Words replacing the scope's, keyed by their path, `controls.layers`.
  final Map<String, String>? strings;

  /// The app's own controls, between the panel toggles and geolocate.
  final List<Widget> children;

  @override
  State<MapControls> createState() => _MapControlsState();
}

final class _MapControlsState extends State<MapControls> {
  late final ValueNotifier<MapPanel?> _openPanel = ValueNotifier(
    widget.openPanel,
  )..addListener(_panelChanged);
  final LayersSelectionEngine _selection = LayersSelectionEngine();
  UnitPreferences? _ownPreferences;

  @override
  void initState() {
    super.initState();
    if (widget.layers) _selection.configure(widget.map);
  }

  @override
  void didUpdateWidget(MapControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.openPanel != widget.openPanel) {
      // The app's own change is not told back to it: it knows the panel it handed, and a handler
      // that sets state would run while this frame builds.
      _openPanel
        ..removeListener(_panelChanged)
        ..value = widget.openPanel
        ..addListener(_panelChanged);
    }
    // The selection is handed the map again only where the map or the toggle changed, as the
    // native SDKs key it, never on a rebuild that changes neither: handed the same map, it asks
    // again for a catalogue whose read failed. Turning the toggle off hands it nothing, so the
    // reader's selection stands for when the toggle comes back.
    if (!identical(oldWidget.map, widget.map) ||
        oldWidget.layers != widget.layers) {
      if (widget.layers) _selection.configure(widget.map);
    }
  }

  @override
  void dispose() {
    _openPanel
      ..removeListener(_panelChanged)
      ..dispose();
    _selection.close();
    super.dispose();
  }

  void _panelChanged() => widget.onOpenPanelChanged?.call(_openPanel.value);

  void _preferencesChanged(UnitPreferences next) {
    if (widget.onUnitPreferencesChanged case final handler?) {
      handler(next);
    }
    if (widget.unitPreferences == null) {
      setState(() => _ownPreferences = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controls = widget;
    final map = controls.map;
    final strings = controls.strings;
    final held =
        controls.unitPreferences ??
        _ownPreferences ??
        UnitPreferences(language: MountayaScope.of(context).language);
    final toggles = <Widget>[
      if (controls.layers)
        PanelToggle(
          panel: MapPanel.layers,
          label: scopeWord(context, 'controls.layers', strings),
          help: scopeWord(context, 'tooltips.layers.description', strings),
          glyph: 'layers',
          child: LayersPanel(
            selection: _selection,
            thumbnail: controls.thumbnail,
            offersTime: controls.offersTime,
            strings: strings,
          ),
        ),
      if (controls.pois)
        PanelToggle(
          panel: MapPanel.pois,
          label: scopeWord(context, 'controls.pois', strings),
          help: scopeWord(context, 'tooltips.pois.description', strings),
          glyph: 'pin',
          child: PoiPanel(map: map, strings: strings),
        ),
      if (controls.preferences)
        PanelToggle(
          panel: MapPanel.preferences,
          label: scopeWord(context, 'controls.preferences', strings),
          help: scopeWord(context, 'tooltips.preferences.description', strings),
          glyph: 'preferences',
          child: PreferencesPanel(
            preferences: held,
            onPreferencesChanged: _preferencesChanged,
            map: map,
            strings: strings,
          ),
        ),
    ];
    final slots = <Widget>[
      if (controls.zoom) ZoomControl(map: map, strings: strings),
      if (toggles.isNotEmpty) ControlChip(children: toggles),
      ...controls.children,
      if (controls.geolocate) GeolocateControl(map: map, strings: strings),
      if (controls.compass) CompassControl(map: map, strings: strings),
    ];
    final stack = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < slots.length; index += 1) ...[
          if (index > 0) const SizedBox(height: _gap),
          slots[index],
        ],
      ],
    );
    final isEnabled = controls.enabled && ControlStack.isEnabledAt(context);
    return MapSpaceBuilder(
      map: map,
      builder: (context, space) => ControlStack(
        openPanel: _openPanel,
        isEnabled: isEnabled,
        map: space.map,
        safeArea: space.safeArea,
        keepClear: space.keepClear,
        // The stack is measured before it is placed, so it stands in its
        // corner of the safe area and clear of the frame in one layout; a
        // stack the map cannot hold whole is cut by the map's edge.
        child: ClipRect(
          clipper: _MapClip(space.map),
          child: CustomSingleChildLayout(
            delegate: _InCorner(
              corner: controls.corner,
              safeArea: space.safeArea,
              keepClear: space.keepClear,
            ),
            child: stack,
          ),
        ),
      ),
    );
  }
}

/// The clip that cuts the stack at the map's edge, [map] in the box the stack
/// is laid out in, or at the box's own where the box is the map's space.
final class _MapClip extends CustomClipper<Rect> {
  const _MapClip(this.map);

  /// Where the map stands in the box, or `null` for the box itself.
  final Rect? map;

  @override
  Rect getClip(Size size) => map ?? Offset.zero & size;

  @override
  bool shouldReclip(_MapClip oldClipper) => map != oldClipper.map;
}

/// The layout that places the stack in its corner of the map's safe area,
/// clear of the watermark's frame, as `controlStackOrigin` places it.
final class _InCorner extends SingleChildLayoutDelegate {
  const _InCorner({
    required this.corner,
    required this.safeArea,
    required this.keepClear,
  });

  /// The corner the stack sits in.
  final MapCorner corner;

  /// The map's safe area, which the stack keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null`.
  final Rect? keepClear;

  /// The stack takes its own height, so one taller than a short map is cut
  /// by the map's edge rather than squeezed.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) => controlStackOrigin(
    corner: corner,
    stack: childSize,
    safeArea: safeArea,
    inset: _inset,
    keepClear: keepClear,
  );

  @override
  bool shouldRelayout(_InCorner oldDelegate) =>
      corner != oldDelegate.corner ||
      safeArea != oldDelegate.safeArea ||
      keepClear != oldDelegate.keepClear;
}
