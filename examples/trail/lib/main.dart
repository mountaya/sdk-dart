/// Trail, the sample app every native Mountaya SDK ships, as the contract's `sdk/trail.yaml`
/// describes it.
///
/// Run it with your settings, `flutter run --dart-define-from-file=.env`, or with none, on its
/// demo itinerary.
library;

import 'package:flutter/widgets.dart';

import 'trail_app.dart';
import 'trail_settings.dart';

void main() {
  runApp(TrailApp(settings: TrailSettings.fromEnvironment()));
}
