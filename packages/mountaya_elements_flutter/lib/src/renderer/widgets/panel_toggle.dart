import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../contracts/map_panel.dart';
import '../rules/panel_layout_beside.dart';
import '../rules/safe_area_in.dart';
import '../rules/touch_target.dart';
import '../rules/watermark_frame.dart';
import 'control_button.dart';
import 'control_stack.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'panel_frame.dart';
import 'panel_popup.dart';

/// The gap between a toggle and the panel it opens, in logical pixels.
const double _panelGap = 8;

/// The toggle of the panel [panel] names, its button standing on the chip
/// around it, its panel floating beside it while open.
///
/// In a control stack it opens its panel in place of any other the stack
/// holds open; anywhere else it holds its own. The panel opens beside its
/// toggle, toward the inside of the map, to the toggle's left where the
/// toggle stands in the map's right half and to its right otherwise,
/// top-aligned with it, and never leaves the map's safe area, the part the
/// device leaves visible: it is offered no more than the safe area's size,
/// and where it would pass an edge it moves back inside, so a panel opened
/// low on a short map rises to end at its bottom ([_BesideToggle]). The map,
/// its safe area and the watermark's frame are the ones the control stack
/// names, `MapControls`' own, which it reads from the map's own view. Where
/// the toggle stands in no stack, the space is the overlay the panel opens
/// in: its safe area, the window's insets met with the overlay's rect, and
/// the frame measured from that safe area's top-left corner, held as a
/// waiting read holds it, since a toggle on its own drives no map. It is laid
/// out as the embed's panel is, Geo's `panelLayoutOf`, over the safe area
/// (`panelLayoutBeside`): 340 logical pixels wide, its width less the stack's
/// room on one no wider than 576, its height capped at its own less the
/// toggle's top in it where the toggle stands in its upper half, and 16 less
/// again on that narrow area, which its `PanelFrame` states to it. A panel
/// never lays over the watermark's frame: one that would reach over it
/// horizontally stands below it, never beside it, offered only the height
/// under it, and where the safe area holds less than one touch target under
/// it, the panel opens whole with its top at the frame's bottom and the map's
/// edge cuts it.
/// A press outside the panel and its toggle closes it and still reaches what
/// it landed on, so a press on another toggle opens that one's panel at once;
/// that needs the `TapRegionSurface` a `WidgetsApp` places. Where no
/// `Overlay` stands above it, as in a bare test, the panel is drawn under
/// the toggle instead.
///
/// The open panel is a popup (`PanelPopup`): assistive technologies read it
/// as a route named [label], the keyboard's focus moves into it, Escape and
/// the platform's back close it, and the focus it held goes back to the
/// toggle as it closes.
final class PanelToggle extends StatefulWidget {
  /// The toggle of [panel], named [label], drawing [glyph], opening [child].
  const PanelToggle({
    super.key,
    required this.panel,
    required this.label,
    required this.glyph,
    this.help = '',
    this.enabled = true,
    required this.child,
  });

  /// The panel's name.
  final MapPanel panel;

  /// What assistive technologies read the toggle as.
  final String label;

  /// The role of the glyph of the scope's control set the toggle draws.
  final String glyph;

  /// What a press does, as assistive technologies read it.
  final String help;

  /// Whether the toggle may be pressed.
  final bool enabled;

  /// The panel, drawn while it is open.
  final Widget child;

  @override
  State<PanelToggle> createState() => _PanelToggleState();
}

final class _PanelToggleState extends State<PanelToggle> {
  final OverlayPortalController _portal = OverlayPortalController();
  final FocusNode _focus = FocusNode(debugLabel: 'PanelToggle');
  ValueNotifier<MapPanel?>? _stack;
  bool _isOpenAlone = false;

  bool get _isOpen => switch (_stack) {
    final stack? => stack.value == widget.panel,
    null => _isOpenAlone,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final stack = ControlStack.maybeOf(context)?.openPanel;
    if (identical(stack, _stack)) return;
    _stack?.removeListener(_stackChanged);
    _stack = stack?..addListener(_stackChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    _stack?.removeListener(_stackChanged);
    _focus.dispose();
    super.dispose();
  }

  void _stackChanged() {
    if (!mounted) return;
    setState(() {});
    // A change made while a frame builds, an app handing the stack the panel
    // it opens, shows or hides the panel once that frame is built: no overlay
    // changes during a build.
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) => _sync());
      return;
    }
    _sync();
  }

  void _sync() {
    if (!mounted) return;
    final isOpen = _isOpen;
    if (isOpen == _portal.isShowing) return;
    if (isOpen) {
      _portal.show();
    } else {
      _portal.hide();
    }
  }

  void _toggle() {
    if (_stack case final stack?) {
      stack.value = stack.value == widget.panel ? null : widget.panel;
      return;
    }
    setState(() => _isOpenAlone = !_isOpenAlone);
    _sync();
  }

  void _close() {
    if (_isOpen) _toggle();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = _isOpen;
    final button = ControlButton(
      label: widget.label,
      help: widget.help,
      enabled: widget.enabled,
      isHeld: isOpen,
      onTap: _toggle,
      focusNode: _focus,
      face: (color) => Glyph(
        name: widget.glyph,
        set: MountayaScope.of(context).controlGlyphs,
        size: controlGlyphSize,
        color: color,
      ),
    );
    if (Overlay.maybeOf(context) == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          // The open panel as a popup named as the toggle is, closed by Escape
          // and the platform's back, handing the focus back to the toggle.
          if (isOpen)
            PanelPopup(
              label: widget.label,
              onClosed: _close,
              returnFocus: _focus,
              child: widget.child,
            ),
        ],
      );
    }
    // The overlay lays the panel out knowing where the toggle stands in it and
    // how large it is, so the panel is placed beside the toggle and held
    // inside the overlay in one layout, with no frame drawn elsewhere first.
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: _overlay,
      child: TapRegion(groupId: this, child: button),
    );
  }

  Widget _overlay(BuildContext context, OverlayChildLayoutInfo info) {
    final toggle = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final box = _stackBox(context, toggle);
    final stack = box == null ? null : ControlStack.maybeOf(context);
    final Rect map;
    final Rect area;
    final Rect? keepClear;
    if (box != null && stack != null) {
      // The map, its safe area and the watermark's frame the stack names,
      // from the corner of the box it fills into the overlay.
      map = stack.map?.shift(box.topLeft) ?? box;
      area = stack.safeArea?.shift(box.topLeft) ?? map;
      keepClear = stack.keepClear?.shift(box.topLeft);
    } else {
      // A toggle on its own keeps to the overlay's safe area, clear of the
      // frame as a waiting read holds it.
      map = Offset.zero & info.overlaySize;
      area = _overlaySafeArea(context, toggle, info.overlaySize) ?? map;
      keepClear = watermarkFrame(area.topLeft);
    }
    final layout = panelLayoutBeside(toggle: toggle, area: area);
    final placed = CustomSingleChildLayout(
      delegate: _BesideToggle(
        toggle: toggle,
        map: map,
        area: area,
        gap: _panelGap,
        layout: layout,
        keepClear: keepClear,
      ),
      child: PanelFrame(
        layout: layout,
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _close(),
          child: PanelPopup(
            label: widget.label,
            onClosed: _close,
            returnFocus: _focus,
            child: widget.child,
          ),
        ),
      ),
    );
    // A panel never leaves the map: the map's edge cuts one that cannot clear
    // the watermark's frame inside it.
    return stack == null
        ? placed
        : ClipRect(clipper: _RectClip(map), child: placed);
  }

  /// The overlay's safe area, the window's insets for its bars and the
  /// display cutout, the view's `viewPadding` and never the on-screen
  /// keyboard, met with where the overlay of [size] stands in the window, read
  /// through where [toggle], the toggle's rect in the overlay, stands in both;
  /// or `null` before the toggle is laid out.
  Rect? _overlaySafeArea(BuildContext context, Rect toggle, Size size) {
    final own = this.context.findRenderObject();
    final view = View.maybeOf(context);
    if (own is! RenderBox || !own.hasSize || view == null) return null;
    final origin = own.localToGlobal(Offset.zero) - toggle.topLeft;
    return safeAreaIn(
      EdgeInsets.fromViewPadding(view.viewPadding, view.devicePixelRatio),
      window: view.physicalSize / view.devicePixelRatio,
      box: origin & size,
    );
  }

  /// The box the control stack around the toggle fills, in the overlay, read
  /// through where [toggle], the toggle's rect in the overlay, stands in it;
  /// or `null` where the toggle stands in no stack.
  Rect? _stackBox(BuildContext context, Rect toggle) {
    final stack = context
        .getElementForInheritedWidgetOfExactType<ControlStack>()
        ?.findRenderObject();
    final own = this.context.findRenderObject();
    if (stack is! RenderBox || own is! RenderBox) return null;
    if (!stack.hasSize || !own.hasSize) return null;
    final inMap = MatrixUtils.transformRect(
      own.getTransformTo(stack),
      Offset.zero & own.size,
    );
    return (toggle.topLeft - inMap.topLeft) & stack.size;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('open', value: _isOpen, ifTrue: 'open'));
  }
}

/// The layout that places an open panel beside its toggle, as
/// `sdk-kotlin`'s `BesideAnchor` places its popup: toward the inside of the
/// map, to the toggle's left where the toggle stands in the map's right half
/// and to its right otherwise, [gap] apart, top-aligned with it; offered no
/// more than the safe area's size, so a panel is never taller or wider than
/// it, and moved back inside it where it would pass an edge; and kept below
/// [keepClear], the watermark's frame, where it would reach over it, its top
/// at the frame's bottom, opening whole and cut by the map's edge where the
/// safe area holds less than one touch target there.
final class _BesideToggle extends SingleChildLayoutDelegate {
  /// A panel beside [toggle], the toggle's rect in the overlay, inside
  /// [area], the safe area of [map], [gap] apart, laid out by [layout], clear
  /// of [keepClear].
  const _BesideToggle({
    required this.toggle,
    required this.map,
    required this.area,
    required this.gap,
    required this.layout,
    this.keepClear,
  });

  /// Where the toggle stands in the overlay.
  final Rect toggle;

  /// Where the map stands in the overlay, whose centre tells the side the
  /// panel opens on and whose edge cuts a panel that cannot clear the frame
  /// inside [area].
  final Rect map;

  /// Where the map's safe area stands in the overlay, which the panel stays
  /// inside.
  final Rect area;

  /// The gap between the toggle and the panel, in logical pixels.
  final double gap;

  /// How the panel is laid out over the map.
  final PanelLayout layout;

  /// The watermark's frame in the overlay, which the panel never lays over,
  /// or `null` for none.
  final Rect? keepClear;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    final width = layout.width ?? area.width;
    final room = _clear(_room(size), _left(_room(size), width), width);
    return BoxConstraints.loose(room.size);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = _left(_room(size), childSize.width);
    final room = _clear(_room(size), left, childSize.width);
    return Offset(
      left,
      clampDouble(
        toggle.top,
        room.top,
        math.max(room.top, room.bottom - childSize.height),
      ),
    );
  }

  /// Where a panel [width] wide stands across [room]: a panel filling a
  /// narrow map at its corner's edge, and any other beside its toggle, held
  /// inside the room.
  double _left(Rect room, double width) {
    final x = layout.fills
        ? area.left + panelFillInset
        : toggle.center.dx > map.center.dx
        ? toggle.left - gap - width
        : toggle.right + gap;
    return clampDouble(x, room.left, math.max(room.left, room.right - width));
  }

  /// [room] less what lies above the bottom of [keepClear], where a panel
  /// [width] wide standing at [left] would reach over it horizontally; where
  /// [room] holds less than one touch target under the frame, no place for a
  /// panel, [room]'s height from the frame's bottom down, so the panel opens
  /// there whole and the map's edge cuts it.
  Rect _clear(Rect room, double left, double width) {
    final frame = keepClear;
    if (frame == null) return room;
    final across = left < frame.right && left + width > frame.left;
    if (!across || frame.bottom <= room.top) return room;
    final under = room.bottom - frame.bottom;
    return under >= touchTarget(defaultTargetPlatform)
        ? Rect.fromLTRB(room.left, frame.bottom, room.right, room.bottom)
        : Rect.fromLTWH(room.left, frame.bottom, room.width, room.height);
  }

  /// The room the panel stands in, the safe area's rect inside the overlay of
  /// [size], or the overlay's where the two share none.
  Rect _room(Size size) {
    final overlay = Offset.zero & size;
    final room = area.intersect(overlay);
    return room.width > 0 && room.height > 0 ? room : overlay;
  }

  @override
  bool shouldRelayout(_BesideToggle oldDelegate) =>
      toggle != oldDelegate.toggle ||
      map != oldDelegate.map ||
      area != oldDelegate.area ||
      gap != oldDelegate.gap ||
      layout != oldDelegate.layout ||
      keepClear != oldDelegate.keepClear;
}

/// The clip that cuts a panel at the map's edge, [rect] in the overlay.
final class _RectClip extends CustomClipper<Rect> {
  const _RectClip(this.rect);

  /// The map's rect in the overlay.
  final Rect rect;

  @override
  Rect getClip(Size size) => rect;

  @override
  bool shouldReclip(_RectClip oldClipper) => rect != oldClipper.rect;
}
