/// Which failure of the device's location reader a `LocationException` is, named alike in all
/// three SDKs: `sdk-kotlin`'s `LocationException.Kind` and `sdk-swift`'s `LocationError.Kind`.
///
/// It is open, as Kotlin's is: the set grows where the reader meets another failure, so a `switch`
/// over it ends in a default arm. It is erased at run time, so a caller compares values.
extension type const LocationExceptionKind._(String value) {
  /// The device has no satellite positioning, or no location services at all, so nothing is read.
  ///
  /// Android's reader reports it; iOS always has the location services.
  static const LocationExceptionKind noProvider = LocationExceptionKind._(
    'noProvider',
  );

  /// Location access went, so nothing is read until a recheck finds it granted again: on Android
  /// between the reader's check and its request, and on iOS as the location services refuse it
  /// while they read (`kCLErrorDenied`).
  ///
  /// The change shows in `DeviceLocationSource.subscribe` too.
  static const LocationExceptionKind permissionRevoked =
      LocationExceptionKind._('permissionRevoked');

  /// The device's location is turned off, so no fix comes until the traveller turns it on again.
  ///
  /// Android's reader reports it once each time the location goes off, and iOS's where the
  /// location services are off as it starts or as they refuse access.
  static const LocationExceptionKind providerDisabled = LocationExceptionKind._(
    'providerDisabled',
  );

  /// The platform's location services reported a failure of their own: on iOS, each error
  /// `CLLocationManager` reports but a refusal of access, [permissionRevoked], and a position it
  /// cannot fix yet, `kCLErrorLocationUnknown`, which it keeps trying to fix and which is never
  /// told.
  ///
  /// The reader keeps reading.
  static const LocationExceptionKind platformFailed = LocationExceptionKind._(
    'platformFailed',
  );

  /// The app asked for background updates and declares no background location mode, so the reader
  /// reads while the app is in use alone, since the platform would end an app reading with the
  /// screen off without one: no `location` under `UIBackgroundModes` on iOS, and on Android
  /// neither `ACCESS_BACKGROUND_LOCATION` nor a foreground service of type `location`.
  ///
  /// Told as the source starts.
  static const LocationExceptionKind backgroundUndeclared =
      LocationExceptionKind._('backgroundUndeclared');

  /// The app asked for background updates and declares no `audio` under `UIBackgroundModes`, so
  /// iOS refuses the audio a voice speaks in with the screen off, and a navigation says nothing
  /// then.
  ///
  /// An app that says nothing aloud needs no `audio` mode and may let it pass. Told as the
  /// source starts, on iOS alone.
  static const LocationExceptionKind audioUndeclared = LocationExceptionKind._(
    'audioUndeclared',
  );
}
