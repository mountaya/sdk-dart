/// Trail's root: the app around its one screen.
library;

import 'package:flutter/widgets.dart';

import 'navigation_panel.dart';
import 'trail_screen.dart';
import 'trail_settings.dart';

/// Trail, drawn with Flutter's widgets library and the SDK's elements, and no design system: the
/// root takes the [settings] read once as the app started, so a test hands in its own.
class TrailApp extends StatelessWidget {
  /// The app over [settings].
  const TrailApp({super.key, required this.settings});

  /// What the app read from its environment, or what a test hands in.
  final TrailSettings settings;

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Trail',
    color: trailAccent,
    textStyle: const TextStyle(fontSize: 15, color: Color(0xff1b1e23)),
    // The map's controls open their panels in an overlay above the screen.
    builder: (context, _) => Overlay(
      initialEntries: [
        OverlayEntry(builder: (context) => TrailScreen(settings: settings)),
      ],
    ),
  );
}
