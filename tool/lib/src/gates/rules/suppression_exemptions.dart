/// Every `// ignore:` and `// ignore_for_file:` outside the printed files, keyed by the file,
/// relative to the repository's root, and then by the diagnostic it silences, valued by the
/// sentence that makes the suppression true (SPEC.md section 7).
///
/// A suppression with no sentence is a claim nobody made, and the gate refuses it.
const Map<String, Map<String, String>> suppressionExemptions = {
  'packages/mountaya_elements_flutter/lib/src/edit/contracts/edit_snap.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/edit/contracts/waypoint_edit.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/camera_fit.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/camera_target.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/cursor_marker_point.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_event.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_layer.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_marker.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_patch.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_readout.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_source.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_state.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/map_tap.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/marker_pin.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/contracts/marker_sprite_disc.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/marker_sprite_glyph.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/marker_sprite.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/queried_feature.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/slot_geometry.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/standing_refusals.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/stripe_pattern.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/symbol_label.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/contracts/zoom_limit.dart': {
    'implementation_imports': _geoEquality,
  },
  'packages/mountaya_elements_flutter/lib/src/map/testing/scripted_frame.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/testing/scripted_label.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/renderer/contracts/profile_coloring.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/renderer/engines/map_libre_surface.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/renderer/widgets/layers_panel.dart':
      {'implementation_imports': _momentText},
  'packages/mountaya_elements_flutter/lib/src/seams/contracts/geolocation_fix.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_navigation_flutter/lib/src/seams/contracts/location_fix.dart':
      {'implementation_imports': _geoEquality},
  'packages/mountaya_elements_flutter/lib/src/map/engines/map_engine.dart': {
    'implementation_imports': _mapReads,
  },
  'packages/mountaya_elements_flutter/lib/src/renderer/engines/request_rules_engine.dart':
      {'implementation_imports': _mapReadsAndIdentity},
  'packages/mountaya_admin/lib/src/transport/engines/client_admin.dart': {
    'implementation_imports': _unitCaller,
  },
  'packages/mountaya_admin/lib/src/webhooks/rules/verify_webhook_delivery.dart':
      {'implementation_imports': _webhookRefusal},
};

/// Why a Flutter package imports Geo's value equality from its `lib/src/`.
const String _geoEquality =
    '`geoEquals` and `geoHash` are package-scoped (SPEC.md section 7), as neither native SDK '
    'publishes its value equality: the Flutter packages\' values compare by Geo\'s, and Dart, '
    'which has no package access, keeps them out of every library a consumer imports.';

/// Why the layers panel writes its time slider's moment through Geo's `lib/src/`.
const String _momentText =
    '`localeMomentText` is package-scoped (SPEC.md section 7), as neither native SDK publishes '
    'the moment its time slider reads, which each writes through its platform\'s locale services '
    'in its panel: Dart\'s are `package:intl`\'s, which Geo holds with their date symbols and '
    'their locale fallback, and Dart, which has no package access, keeps it out of every library '
    'a consumer imports.';

/// Why the elements package reads a client's credential through the client's `lib/src/`.
const String _mapReads =
    '`Mountaya.credential`, `Mountaya.mapHeaderChanges`, `Mountaya.readMapAddress` and '
    '`Mountaya.organizationReadBudget` are package-scoped (SPEC.md section 7), as both native '
    'SDKs keep them internal: a map signs the requests it makes for itself with them, reads the '
    'elevation tiles its readout needs through the client and draws its watermark once one '
    'attempt of its organization read has waited its budget, and Dart, which has no package '
    'access, keeps them out of every library a consumer imports.';

/// Why the request hook reads the client's credential and identity through its `lib/src/`.
const String _mapReadsAndIdentity =
    '`Mountaya.credential`, `Mountaya.mapHeaderChanges`, `clientIdentity` and '
    '`clientIdentityHeader` are package-scoped (SPEC.md section 7), as both native SDKs keep '
    'them internal: a map signs the requests it makes for itself with them and names the SDK '
    'that makes them, and Dart, which has no package access, keeps them out of every library a '
    'consumer imports.';

/// Why the admin unit reads the transport a client calls through from the client's `lib/src/`.
const String _unitCaller =
    '`Mountaya.operationCaller` is package-scoped (SPEC.md section 7), as the contract leaves how a '
    'unit reaches the core\'s transport to each SDK and publishes no name for it: the admin unit '
    'calls its operations through the client it extends, and Dart, which has no package access, '
    'keeps the transport out of every library a consumer imports.';

/// Why the admin unit's verification throws the refusal the client's ladder declares.
const String _webhookRefusal =
    '`WebhookSignatureException` and `WebhookSignatureReason` are package-scoped (SPEC.md section '
    '7): the refusal of a delivery is a row of the client\'s error ladder, which no class of '
    'another package can extend, so `on MountayaException` catches it, and receiving a delivery is '
    'the admin unit\'s, whose barrel alone publishes the two; Dart, which has no package access, '
    'keeps them out of every library of the client a consumer imports.';
