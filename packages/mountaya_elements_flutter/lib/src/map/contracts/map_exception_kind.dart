/// The kind of a command a map engine refuses, named alike in all three SDKs: `sdk-swift`'s
/// `MapError.Kind` and `sdk-kotlin`'s `MapException.Kind`.
///
/// The map engines' refusals have no class in the error ladder, so each is named by a kind
/// instead, and each kind carries the contract's spelling of it, [id].
///
/// The kinds are the native SDKs': what a command names that is not there is told apart by what it
/// is, a layer, a terrain, a marker, an overlay or a result, where the contract's map fixtures
/// spell every one `not-found`. A query the map gave up on completes with [cancelled], the reason
/// the engine aborts its `AbortSignal` with.
///
/// It is open, as both native SDKs' kinds are: the set grows where a map refuses another command,
/// so a `switch` over it ends in a default arm. It wraps the kind's [name] rather than its [id],
/// since several kinds share the contract's `not-found`, and it is erased at run time, so a caller
/// compares values.
extension type const MapExceptionKind._(String name) {
  /// A layer no command added, or one a command removed.
  static const MapExceptionKind layerNotFound = MapExceptionKind._(
    'layerNotFound',
  );

  /// A terrain the Tile API's catalogue does not list.
  static const MapExceptionKind terrainNotFound = MapExceptionKind._(
    'terrainNotFound',
  );

  /// A marker no command added, or one a command removed.
  static const MapExceptionKind markerNotFound = MapExceptionKind._(
    'markerNotFound',
  );

  /// A marker, a waypoint, a camera or a box placed at a position that names no place a map
  /// draws.
  static const MapExceptionKind positionRefused = MapExceptionKind._(
    'positionRefused',
  );

  /// A number a camera cannot take: a zoom, a bearing, a pitch, a zoom limit or a fit's ceiling
  /// that is not finite, or a fit's padding or duration that is not a finite number from 0 up.
  static const MapExceptionKind numberRefused = MapExceptionKind._(
    'numberRefused',
  );

  /// A zoom window a camera cannot be held to, as `setZoomBounds` states one: a floor under the
  /// renderer's, or a floor above the ceiling.
  static const MapExceptionKind zoomBoundsRefused = MapExceptionKind._(
    'zoomBoundsRefused',
  );

  /// A pan lock that encloses no area once it is read as a lock, which Geo's rule refuses before
  /// the renderer sees it, named as both native SDKs name it.
  static const MapExceptionKind maxBoundsRefused = MapExceptionKind._(
    'maxBoundsRefused',
  );

  /// A locate the device's geolocation answered with no fix; nothing moved.
  static const MapExceptionKind fixRefused = MapExceptionKind._('fixRefused');

  /// A call a closed map refuses, since nothing would follow it.
  static const MapExceptionKind closed = MapExceptionKind._('closed');

  /// A tile specification holding a source of a type the contract does not declare; nothing of it
  /// is drawn.
  static const MapExceptionKind typeRefused = MapExceptionKind._('typeRefused');

  /// An overlay the layers catalogue lists under neither kind.
  static const MapExceptionKind overlayNotFound = MapExceptionKind._(
    'overlayNotFound',
  );

  /// A slug or an id naming something of the other kind: an enrichment drawn as the classic
  /// overlay, or an edit of a result of another kind.
  static const MapExceptionKind kindMismatch = MapExceptionKind._(
    'kindMismatch',
  );

  /// A Data API result no command drew under the id named, or one a removal or a clear took off.
  static const MapExceptionKind analysisNotFound = MapExceptionKind._(
    'analysisNotFound',
  );

  /// An edit that states a member to ask again with, of a result drawn from an answer handed over,
  /// which holds no input to merge it onto.
  static const MapExceptionKind noInput = MapExceptionKind._('noInput');

  /// A call the map gave up on: a query a later run, a removal or a clear of its kind cancelled.
  static const MapExceptionKind cancelled = MapExceptionKind._('cancelled');

  /// The kind as the contract spells it, kebab-case: `not-found` for every kind of thing a command
  /// names that is not there, `window-refused` for [zoomBoundsRefused] and `bounds-refused` for
  /// [maxBoundsRefused], as the contract's map fixtures write them, and a kind this build does not
  /// know spelled from its own name.
  String get id => switch (name) {
    'layerNotFound' ||
    'terrainNotFound' ||
    'markerNotFound' ||
    'overlayNotFound' ||
    'analysisNotFound' => 'not-found',
    'zoomBoundsRefused' => 'window-refused',
    'maxBoundsRefused' => 'bounds-refused',
    _ => [
      for (final letter in name.split(''))
        letter == letter.toLowerCase() ? letter : '-${letter.toLowerCase()}',
    ].join(),
  };
}
