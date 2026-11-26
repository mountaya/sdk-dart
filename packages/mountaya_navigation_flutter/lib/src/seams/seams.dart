/// The `seams` topic's published names: where a navigation's positions come from and the voice
/// that says each maneuver.
///
/// The platform's location reader and speech, `PlatformLocation` and `PlatformSpeech` under
/// `engines/`, are internal: the seams published here wrap them, each exported with `show` as it
/// is written. So is the source `LocationSource.fromStream` makes, which is reached through that
/// constructor alone.
library;

export 'contracts/location_accuracy.dart' show LocationAccuracy;
export 'contracts/location_authorization.dart' show LocationAuthorization;
export 'contracts/location_exception.dart' show LocationException;
export 'contracts/location_exception_kind.dart' show LocationExceptionKind;
export 'contracts/location_rate.dart' show LocationRate;
export 'contracts/location_source.dart' show LocationSource;
export 'contracts/location_standing.dart' show LocationStanding;
export 'contracts/navigation_voice.dart' show NavigationVoice;
export 'contracts/speech_exception.dart' show SpeechException;
export 'contracts/speech_exception_kind.dart' show SpeechExceptionKind;
export 'engines/device_location_source.dart' show DeviceLocationSource;
export 'engines/inert_location_source.dart' show InertLocationSource;
export 'engines/inert_navigation_voice.dart' show InertNavigationVoice;
export 'engines/replay_location_source.dart' show ReplayLocationSource;
export 'engines/speech_navigation_voice.dart' show SpeechNavigationVoice;
