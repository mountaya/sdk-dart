/// One navigation, from Start to Stop.
library;

import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

/// One navigation, from Start to Stop: the engine following the whole itinerary, built on the
/// location source Start picked, what the sheet reads of it, and what it draws on the map as it
/// goes.
///
/// Each Start builds one and each Stop ends it, as the native SDKs' Trail does, so turning
/// Replay on or off moves the next navigation and never the one running.
///
/// It closes neither the location source nor the voice it was handed: the app that made each
/// closes it.
final class TrailRun {
  /// A run over [engine], drawing on [map] the route it follows and following the traveller with
  /// the camera.
  TrailRun({required this.engine, required this._map})
    : state = NavigationListenable(engine) {
    _following = engine.subscribe().listen(_follow);
  }

  /// The engine following the itinerary, by its id.
  final DeviceNavigationEngine<String> engine;

  /// The navigation as the sheet reads it.
  final NavigationListenable state;

  final MapEngine? _map;
  late final StreamSubscription<NavigationState> _following;
  FollowedRoute? _previewed;

  // trail: trail.stop
  /// Ends the navigation: the engine stops, which stops the positions and hushes the voice, and is
  /// closed, and the map stops following it and lets its route go.
  void stop() {
    unawaited(_following.cancel());
    state.dispose();
    engine
      ..stop()
      ..close();
    _map?.clearGeometry(GeometrySlot.preview);
  }

  // trail: trail.progress
  /// Draws the route followed in the map's preview slot, and has the camera follow the traveller.
  void _follow(NavigationState state) {
    final map = _map;
    if (map == null) return;
    final route = state.route;
    if (!identical(route, _previewed)) {
      _previewed = route;
      if (route == null) {
        map.clearGeometry(GeometrySlot.preview);
      } else {
        map.setGeometry(GeoJsonLineString(route.line), GeometrySlot.preview);
      }
    }
    final progress = state.progress;
    if (route != null && progress != null) {
      map.ease(
        CameraTarget(
          center: positionAtMetersRoute(route, progress.along),
          zoom: 16,
        ),
      );
    }
  }
}
