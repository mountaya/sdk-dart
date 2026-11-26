import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show prepareFormatDateTime;

/// Whether the elements asked for the dates to be prepared in this process.
bool _isAsked = false;

/// What [prepareFormatDateTimeOnce] calls once the frame is drawn: Geo's own
/// `prepareFormatDateTime`, or what a test counts in its place.
@visibleForTesting
Future<void> Function() formatDateTimePreparation = prepareFormatDateTime;

/// Has Geo decode the time-zone data `formatDateTime` reads on another isolate,
/// once the frame being built is drawn and once in the process
/// (`prepareFormatDateTime`), so no frame the elements draw pays for the first
/// date or time of day an app writes in a zone through Geo, a cut-off or a
/// place's `date` field among them: some 4 ms on a desktop computer and several
/// frames' worth on a phone, on the UI isolate, where nothing prepared it.
///
/// The scope and the widgets that write a date call it as they build; nothing
/// waits for it.
void prepareFormatDateTimeOnce() {
  if (_isAsked) return;
  _isAsked = true;
  SchedulerBinding.instance.addPostFrameCallback((_) {
    unawaited(formatDateTimePreparation());
  });
}

/// Forgets that [prepareFormatDateTimeOnce] asked, so a test reads its first
/// call again.
@visibleForTesting
void debugForgetFormatDateTimePreparation() {
  _isAsked = false;
}
