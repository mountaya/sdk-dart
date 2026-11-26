import 'dart:ui' show FlutterView;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../rules/safe_area_in.dart';

/// A box that builds what it holds with the window's safe area inside it
/// (`safeAreaIn`): the part of a map the device leaves visible, the system
/// status bar, a notch or display cutout and every other window inset left
/// out, so a map drawn full bleed keeps what must be seen inside it.
///
/// The insets are the ones the operating system reports for its bars and the
/// display cutout, the view's own `viewPadding`, `View.of`, never an inherited
/// `MediaQuery`, which a widget above the map can rewrite, and never the view's
/// `padding`, which `dart:ui` derives as `viewPadding` less the on-screen
/// keyboard's `viewInsets`: the keyboard neither adds to the safe area nor
/// shrinks it, so nothing in it moves as the keyboard comes and goes. The
/// box's place in the window is read once it is laid
/// out, and again after every frame drawn while it stands, since a box moves
/// in the window with no layout of its own: a scroll view scrolling it, a
/// sheet or a route sliding it, a transform moving it, the window's metrics
/// changing. A read asks for no frame, so a still screen costs nothing, and
/// the box is built again only where its safe area moved. Until the first
/// measure it is the whole box, and a box laid out at another size keeps the
/// room its safe area stands inside each edge until it is measured again.
final class SafeAreaBuilder extends StatefulWidget {
  /// A box building [builder] with the safe area in it, telling
  /// [onMeasured] each place it is measured at.
  const SafeAreaBuilder({super.key, this.onMeasured, required this.builder});

  /// Called with where the box stands in the window, in its logical pixels,
  /// and the safe area in the box's own, from its top-left corner, after the
  /// first measure and each later one that finds either moved.
  final void Function(Rect box, Rect safeArea)? onMeasured;

  /// Called to build what the box holds, with the safe area in the box's own
  /// logical pixels, from its top-left corner.
  final Widget Function(BuildContext context, Rect safeArea) builder;

  @override
  State<SafeAreaBuilder> createState() => _SafeAreaBuilderState();
}

final class _SafeAreaBuilderState extends State<SafeAreaBuilder> {
  /// How far the safe area stands inside each of the box's edges, none until
  /// the first measure, so that a box laid out again at another size before
  /// it is measured keeps them.
  EdgeInsets _insets = EdgeInsets.zero;
  FlutterView? _view;

  /// Where the box stood in the window as last told to
  /// [SafeAreaBuilder.onMeasured], or `null` before the first measure.
  Rect? _toldBox;

  /// The safe area last told to [SafeAreaBuilder.onMeasured].
  Rect? _toldSafeArea;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.maybeOf(context);
  }

  /// Measures the box once the next frame is drawn, whatever draws it, and
  /// watches the frame after it, for as long as the box stands: a frame
  /// callback asks for no frame of its own.
  void _watch() => SchedulerBinding.instance.addPostFrameCallback(_frameDrawn);

  void _frameDrawn(Duration _) {
    if (!mounted) return;
    _measure();
    _watch();
  }

  void _measure() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final view = _view;
    if (view == null) return;
    final size = box.size;
    final placed = box.localToGlobal(Offset.zero) & size;
    final safeArea = safeAreaIn(
      EdgeInsets.fromViewPadding(view.viewPadding, view.devicePixelRatio),
      window: view.physicalSize / view.devicePixelRatio,
      box: placed,
    );
    final insets = EdgeInsets.fromLTRB(
      safeArea.left,
      safeArea.top,
      size.width - safeArea.right,
      size.height - safeArea.bottom,
    );
    if (insets != _insets) setState(() => _insets = insets);
    if (placed == _toldBox && safeArea == _toldSafeArea) return;
    _toldBox = placed;
    _toldSafeArea = safeArea;
    widget.onMeasured?.call(placed, safeArea);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = Offset.zero & constraints.biggest;
      final safeArea = _insets.deflateRect(box);
      return widget.builder(
        context,
        safeArea.width < 0 || safeArea.height < 0
            ? Rect.fromLTWH(safeArea.left, safeArea.top, 0, 0)
            : safeArea,
      );
    },
  );
}
