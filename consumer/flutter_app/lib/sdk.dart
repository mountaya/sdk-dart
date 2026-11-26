/// The four packages' public libraries as an app takes them, in one namespace: the build
/// compiles every library each barrel reaches, and two packages publishing one name for two
/// things fail it, as they would fail an app that imports both.
library;

export 'package:mountaya_client/mountaya_client.dart';
export 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
export 'package:mountaya_geo/mountaya_geo.dart';
export 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';
