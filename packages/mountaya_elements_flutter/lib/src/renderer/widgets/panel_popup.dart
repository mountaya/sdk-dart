import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A panel opened over the map as a popup, the way a platform's own popup behaves.
///
/// Assistive technologies read it as a route of its own named [label], so a screen reader
/// announces it as it opens and keeps its reading inside it, what stands behind it left out of
/// their reading while it is open, and their own gesture for leaving it closes it. The keyboard's
/// focus moves into it once it is laid out, whatever held the focus before, so Tab walks its rows.
/// Escape from a hardware keyboard closes it, and so does the platform's back gesture or button
/// where it stands in a route: the back closes the popup opened last, and no other, before the
/// screen beneath it, and the app's own `PopScope` handlers are not told of it. Each calls
/// [onClosed], which takes the panel away. As it goes, the focus it held goes back to
/// [returnFocus], the control that opened it; focus the reader moved elsewhere stays where it is.
final class PanelPopup extends StatefulWidget {
  /// A popup named [label] over [child], closed through [onClosed].
  const PanelPopup({
    super.key,
    required this.label,
    required this.onClosed,
    this.returnFocus,
    required this.child,
  });

  /// What assistive technologies read the popup as.
  final String label;

  /// Called where Escape or the platform's back asks the popup to close.
  final VoidCallback onClosed;

  /// The node the focus goes back to as the popup goes, where the popup held it.
  final FocusNode? returnFocus;

  /// The panel.
  final Widget child;

  @override
  State<PanelPopup> createState() => _PanelPopupState();
}

final class _PanelPopupState extends State<PanelPopup> {
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'PanelPopup');

  /// The entry the popup holds in its route's own history while it stands, which the route's
  /// back takes first, the one added last before any other, and which the app's own `PopScope`
  /// handlers are not told of.
  LocalHistoryEntry? _entry;

  /// The route the entry was added to.
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    // Autofocus moves the focus in only where nothing beside the popup holds it, so the popup asks
    // for it once it is laid out, whatever held it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_scope.hasFocus) _scope.requestFocus();
      _holdBack();
    });
  }

  @override
  void activate() {
    super.activate();
    // A popup moved in the tree takes its place in its route's history again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _holdBack();
    });
  }

  @override
  void deactivate() {
    // The popup leaves before its children do, so the focus it holds is still read here.
    if (_scope.hasFocus) widget.returnFocus?.requestFocus();
    _letGoBack();
    super.deactivate();
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  /// Takes a place in the route's own history, so the platform's back closes this popup before
  /// anything the route shows, and tells the platform the app handles the back while it stands,
  /// which Android's predictive back asks before it hands Flutter a back at all.
  void _holdBack() {
    if (_entry != null) return;
    final route = ModalRoute.of(context);
    if (route == null) return;
    final entry = LocalHistoryEntry(
      onRemove: _backed,
      impliesAppBarDismissal: false,
    );
    _entry = entry;
    _route = route;
    route.addLocalHistoryEntry(entry);
    const NavigationNotification(canHandlePop: true).dispatch(context);
  }

  /// Closes the popup where the route's back took its entry, and nothing where the popup gave the
  /// entry back itself as it went.
  void _backed() {
    if (_entry == null || !mounted) return;
    _entry = null;
    _route = null;
    widget.onClosed();
  }

  /// Gives back the popup's place in its route's history as it goes, and once the frame is built
  /// lets the navigator say again whether the app handles the back.
  void _letGoBack() {
    final entry = _entry;
    final route = _route;
    _entry = null;
    _route = null;
    if (entry == null || route == null) return;
    entry.remove();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shown = route.subtreeContext;
      if (shown == null || !shown.mounted || !route.isCurrent) return;
      // The navigator answers what it can pop instead, a popup still open among it.
      const NavigationNotification(canHandlePop: false).dispatch(shown);
    });
  }

  @override
  Widget build(BuildContext context) => BlockSemantics(
    child: Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.label,
      // An assistive technology's own gesture for leaving a popup, which reaches nothing behind it.
      onDismiss: widget.onClosed,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClosed,
        },
        child: FocusScope(node: _scope, autofocus: true, child: widget.child),
      ),
    ),
  );
}
