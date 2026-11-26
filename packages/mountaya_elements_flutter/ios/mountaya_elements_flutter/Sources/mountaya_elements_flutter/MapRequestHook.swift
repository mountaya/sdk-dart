import Foundation
import MapLibre

/// MapRequestHook is MapLibre's one request hook on iOS, held for the process: the delegate of
/// MapLibre's network configuration, which every request MapLibre makes for itself, for a style, a
/// tile, a sprite or a glyph, passes through before it leaves and again as its answer arrives.
///
/// Every live map holds it under a number of its own, in every Flutter engine of the process, and it
/// reads the platform and decides nothing. `willSend` gives each request the headers of the map that
/// held the hook last among those one of whose rules finds the request's address, each of that
/// map's rules finding it in the order Dart wrote them, a later rule's header over an earlier one's,
/// and records on the request which headers it set. MapLibre sends its requests through the session
/// `session(for:)` answers, whose delegate takes off a redirect exactly the headers the hook set on
/// the request it follows, every credential header besides where it leads to another origin, and
/// sets those of the rules at its own address, so a credential never follows a redirect to another
/// host, whatever the rules held when the redirect arrives. `didReceive` hears each answer: one of
/// 400 or more with its status, a request that failed with no answer, as it does offline, with none,
/// a request MapLibre withdrew never, and one of 200 to 299, or 304, where one of the patterns a map
/// asked to hear finds its address, each at the address MapLibre asked for, whatever redirect it
/// followed, as on Android: the answer and the failure name the address the last redirect led to,
/// so the hook keeps the address asked for beside each request, moving it with each redirect. A
/// request one of the winning map's rules blocks is marked as it is signed, and the session the hook
/// answers fails it before it touches the network (`MapRequestBlocker`), heard as a request that
/// reached no answer; an answer of 200 to 299 whose body is a TileJSON stating a credit is heard
/// with that credit by every engine, whatever its maps asked to hear. Each
/// answer goes to every engine one of whose maps it may be, and what it means is Dart's to decide;
/// the engine whose map's rules gave the request its headers at its last hop hears with it that
/// map's number and the number of the credential those rules gave. The hook keeps both for at most
/// `awaitingLimit` requests awaiting an answer, the oldest forgotten first.
///
/// The delegate MapLibre held before a map first held the hook is kept, every call is handed to it
/// first, and it is given back as the last map lets go, when no rule is applied any more: the
/// credential never outlives the last map. Where it answers a session of its own, MapLibre's
/// requests leave on that session, whose redirects the hook never sees, so the hook signs none of
/// them: a credential it set would follow any redirect. A map first holding the hook makes it the
/// delegate again where another took its place, and a delegate that hands a call back to the hook,
/// as one that took its place while keeping it does, is answered by the hook alone, so the two
/// never recurse. MapLibre holds its delegate weakly and calls it on threads of its own, so the hook
/// is one object the process keeps, and what it reads is behind a lock. An answer's address is
/// matched against the maps' patterns outside that lock, on the maps as they stand as it arrives, so
/// a tile no map asked to hear takes the lock no longer than a copy of that list; where a map held
/// or let go of the hook in between, the address is matched again under the lock, so an answer goes
/// to the engines the maps holding the hook name as it is handed on. The session the hook
/// answers is made once for the process and kept as the last map lets go, since MapLibre may still
/// be creating a task on it on a thread of its own; it is made again only inside `session(for:)`,
/// where MapLibre hands the hook another configuration. What an engine hears waits in order until
/// `drain` hands it on, and its listener's wake is called on a thread of MapLibre's as the first
/// answer of a batch arrives, so the plugin tells Dart at most once a frame. `maplibre_gl` sets no
/// delegate of its own: it sends the headers an app sets through it by a protocol class on
/// MapLibre's session configuration, which the hook's session is built with too.
final class MapRequestHook: NSObject, MLNNetworkConfigurationDelegate {
  /// shared is the process's one hook.
  static let shared = MapRequestHook()

  /// Answer is an answer the hook heard: the address of the request, the status its answer carried,
  /// or nil where the request reached no answer, for the engine whose map's rules gave the request
  /// its headers, that map's number and the number of the credential they gave, nil for every other
  /// engine, and the credit a TileJSON the answer held states, or nil.
  struct Answer: Equatable {
    let url: String
    let status: Int?
    let map: Int64?
    let credential: Int64?
    let attribution: String?

    init(
      url: String, status: Int?, map: Int64? = nil, credential: Int64? = nil,
      attribution: String? = nil
    ) {
      self.url = url
      self.status = status
      self.map = map
      self.credential = credential
      self.attribution = attribution
    }
  }

  /// Listener is where one Flutter engine hears what the hook heard for its maps: the answers wait
  /// for it until `drain` hands them on, and `wake` is called as the first of a batch arrives.
  final class Listener {
    fileprivate let wake: () -> Void
    /// heard is what waits to be handed on, behind the hook's lock.
    fileprivate var heard: [Answer] = []
    /// isWaking is whether `wake` was called for what waits, behind the hook's lock and cleared by
    /// `drain`.
    fileprivate var isWaking = false

    init(wake: @escaping () -> Void) {
      self.wake = wake
    }
  }

  /// Held is a map holding the hook: the engine it hears through, its number there, the number of
  /// the credential its rules give, its rules and the patterns of the answers it hears.
  private struct Held {
    let listener: Listener
    let map: Int64
    let credential: Int64
    let rules: [MapRequestRule]
    let reported: [NSRegularExpression]
  }

  /// Awaiting is what the hook keeps of a request until its answer: the address MapLibre asked for,
  /// which no redirect moves, and the map whose rules gave the request its headers at its last hop,
  /// or nil where none did.
  private struct Awaiting {
    let asked: String
    let signer: Held?
  }

  /// awaitingLimit is the most requests the hook keeps what it knows of until their answers:
  /// MapLibre tells nothing of a request it withdrew, so past the limit the oldest is forgotten
  /// first, and an answer to it then heard is told at the address it names, with no map's number.
  static let awaitingLimit = 1024

  /// handingOn is the key the thread a call is being handed on from carries while it is, so a
  /// delegate that hands the call back is answered by the hook alone.
  private static let handingOn = "com.mountaya.flutter.elements.request-hook.handing-on"

  private let lock = NSLock()
  /// held is every map holding the hook, in the order each first held it: the last holds it last.
  private var held: [Held] = [] {
    didSet { heldChanges &+= 1 }
  }
  /// heldChanges counts the changes made to `held`, behind the lock, so an answer matched outside it
  /// on the maps as they stood knows, as it is handed on, whether they still stand so.
  private var heldChanges = 0
  /// awaiting is what the hook keeps of each request awaiting an answer, by the address it is at
  /// now, the one its last redirect led to, behind the lock: MapLibre asks for an address once at a
  /// time.
  private var awaiting = OldestFirst<Awaiting>(limit: MapRequestHook.awaitingLimit)
  /// previous is the delegate MapLibre held before the first map held the hook.
  private weak var previous: MLNNetworkConfigurationDelegate?
  /// isSessionForeign is whether `previous` answers a session of its own, which MapLibre's requests
  /// leave on, so the hook signs none: its redirects never reach the hook.
  private var isSessionForeign = false
  private var redirecting: URLSession?
  private var redirectingConfiguration: URLSessionConfiguration?

  /// attach has the map numbered `map` of `listener`'s engine hold the hook with `rules`, whose
  /// headers Dart numbered `credential`, hearing the answers of 200 to 299, or 304, to the addresses
  /// the regular expressions `reported` find. A map holding the hook for the first time holds it
  /// last, and the hook is made MapLibre's delegate where it is not; one that holds it already keeps
  /// its place, its rules replaced. It is called on the main thread, where MapLibre's configuration
  /// is set.
  func attach(
    listener: Listener, map: Int64, credential: Int64, rules: [MapRequestRule], reported: [String]
  ) {
    let patterns = reported.compactMap { try? NSRegularExpression(pattern: $0) }
    let next = Held(
      listener: listener, map: map, credential: credential, rules: rules, reported: patterns)
    lock.lock()
    if let index = held.firstIndex(where: { $0.listener === listener && $0.map == map }) {
      held[index] = next
      lock.unlock()
      return
    }
    if !held.contains(where: { $0.listener === listener }) {
      // What waits from before the engine's maps last let go is no map's.
      listener.heard.removeAll()
      listener.isWaking = false
    }
    held.append(next)
    lock.unlock()
    let configuration = MLNNetworkConfiguration.sharedManager
    if configuration.delegate !== self {
      let replaced = configuration.delegate
      lock.lock()
      previous = replaced
      lock.unlock()
      configuration.delegate = self
      // Whether the delegate taken back answers a session of its own is read now, so the first
      // request is not signed for a session whose redirects the hook never sees.
      _ = session(for: configuration)
    }
  }

  /// release lets go of the hook for the map numbered `map` of `listener`'s engine.
  func release(listener: Listener, map: Int64) {
    releaseWhere { $0.listener === listener && $0.map == map }
  }

  /// releaseAll lets go of the hook for every map of `listener`'s engine, as the engine goes or its
  /// Dart side starts afresh.
  func releaseAll(listener: Listener) {
    releaseWhere { $0.listener === listener }
  }

  /// drain hands on every answer heard for `listener`'s engine since the last drain, in the order
  /// they were heard.
  func drain(listener: Listener) -> [Answer] {
    lock.lock()
    defer { lock.unlock() }
    let drained = listener.heard
    listener.heard.removeAll()
    listener.isWaking = false
    return drained
  }

  /// releaseWhere lets go of every map `releases` names; where none holds the hook any more, MapLibre
  /// is given back the delegate it held before, on the main thread. The session the hook answers is
  /// kept, never invalidated here: MapLibre may be creating a task on it on a thread of its own.
  private func releaseWhere(_ releases: (Held) -> Bool) {
    lock.lock()
    let kept = held.filter { !releases($0) }
    guard kept.count != held.count else {
      lock.unlock()
      return
    }
    for map in held where !kept.contains(where: { $0.listener === map.listener }) {
      map.listener.heard.removeAll()
      map.listener.isWaking = false
    }
    held = kept
    guard kept.isEmpty else {
      lock.unlock()
      return
    }
    awaiting.removeAll()
    let restoring = previous
    previous = nil
    isSessionForeign = false
    lock.unlock()
    let configuration = MLNNetworkConfiguration.sharedManager
    if configuration.delegate === self {
      configuration.delegate = restoring
    }
  }

  /// hear hands `answer` to every engine one of whose maps may be its own, waking each whose batch
  /// it opens; the engine of `signer`, the map whose rules gave the request its headers, hears that
  /// map's number and the number of the credential they gave with it.
  private func hear(_ answer: Answer, signer: Held?) {
    let failed = answer.status.map { $0 >= Self.firstFailingStatus } ?? true
    // A TileJSON's credit is every engine's: a style names its sources' TileJSONs, which no map
    // knows before the style loads.
    let toAll = failed || answer.attribution != nil
    // The patterns are matched on the maps as they stand now, outside the lock: every tile of the
    // base map arrives here, and no other thread waits on the lock while they are.
    lock.lock()
    let maps = held
    let changes = heldChanges
    lock.unlock()
    let matching = Self.listeners(of: maps, hearing: answer.url, toAll: toAll)
    var woken: [Listener] = []
    lock.lock()
    // A map held or let go of the hook since: the maps holding it now are matched instead.
    let listeners =
      changes == heldChanges
      ? matching : Self.listeners(of: held, hearing: answer.url, toAll: toAll)
    for listener in listeners {
      if let signer, signer.listener === listener {
        listener.heard.append(
          Answer(
            url: answer.url, status: answer.status, map: signer.map, credential: signer.credential,
            attribution: answer.attribution))
      } else {
        listener.heard.append(answer)
      }
      if !listener.isWaking {
        listener.isWaking = true
        woken.append(listener)
      }
    }
    lock.unlock()
    for listener in woken {
      listener.wake()
    }
  }

  /// listeners answers the engines of `maps` the answer to `url` may be the map of, each once, in the
  /// order their maps first held the hook: each engine one of whose maps' patterns finds `url`, and
  /// every engine where `toAll`.
  private static func listeners(of maps: [Held], hearing url: String, toAll: Bool) -> [Listener] {
    let range = NSRange(url.startIndex..., in: url)
    var listeners: [Listener] = []
    for map in maps where !listeners.contains(where: { $0 === map.listener }) {
      if toAll || map.reported.contains(where: { $0.firstMatch(in: url, range: range) != nil }) {
        listeners.append(map.listener)
      }
    }
    return listeners
  }

  /// sign gives `request`, now at `url`, the headers the rules of every map holding the hook give
  /// it, recording on it which it set, or marks it blocked where one of the winning map's rules
  /// finding it blocks it, and keeps, until the address's answer, the address MapLibre asked for,
  /// `asked`, and the map whose rules gave the headers, forgetting what was kept for the address
  /// before. A request at the address MapLibre asked for that no map's rule finds keeps nothing, its
  /// answer naming that address already.
  private func sign(_ request: NSMutableURLRequest, at url: String, asked: String) {
    lock.lock()
    let maps = held
    lock.unlock()
    // The rules are read outside the lock, as MapLibre's threads send each request.
    let winner = MapRequestRules.winner(for: url, in: maps.map(\.rules))
    lock.lock()
    if winner != nil || asked != url {
      awaiting[url] = Awaiting(asked: asked, signer: winner.map { maps[$0] })
    } else {
      awaiting[url] = nil
    }
    lock.unlock()
    MapRequestRules.sign(
      request, with: winner.map { MapRequestRules.headers(for: url, of: maps[$0].rules) } ?? [:],
      isBlocked: winner.map { MapRequestRules.blocks(url, of: maps[$0].rules) } ?? false)
  }

  /// unsign answers what the hook kept of the request now at `url`, which it forgets, or nil where
  /// it kept nothing.
  private func unsign(_ url: String) -> Awaiting? {
    lock.lock()
    defer { lock.unlock() }
    return awaiting.remove(url)
  }

  /// handOn hands a call to the delegate MapLibre held before the first map held the hook, answering
  /// what it answers, or nil where there is none, or where the call is one that delegate handed back
  /// to the hook while the hook was handing it one: the hook answers that call alone, and nothing
  /// recurses.
  private func handOn<T>(_ call: (MLNNetworkConfigurationDelegate) -> T?) -> T? {
    lock.lock()
    let next = previous
    lock.unlock()
    guard let next else { return nil }
    let thread = Thread.current.threadDictionary
    guard thread[Self.handingOn] == nil else { return nil }
    thread[Self.handingOn] = true
    defer { thread.removeObject(forKey: Self.handingOn) }
    return call(next)
  }

  /// isHandedBack is whether the running call is one the delegate the hook hands calls to handed
  /// back to it, which the outer call the hook is making answers.
  private var isHandedBack: Bool {
    Thread.current.threadDictionary[Self.handingOn] != nil
  }

  /// ownSession is the session the hook answers, made from MapLibre's own session configuration,
  /// which `maplibre_gl`'s protocol class and the app's settings live in, `MapRequestBlocker` first
  /// among its protocol classes so a request a rule blocks is failed before it touches the network:
  /// one for the process, made again where MapLibre holds another configuration, the requests
  /// already on their way finishing on the session they left on.
  private func ownSession(for configuration: MLNNetworkConfiguration) -> URLSession {
    // MapLibre's own session configuration answers its default where none was set.
    let made: URLSessionConfiguration = configuration.sessionConfiguration ?? .default
    lock.lock()
    defer { lock.unlock() }
    if let session = redirecting, redirectingConfiguration === made {
      return session
    }
    redirecting?.finishTasksAndInvalidate()
    // The session copies the configuration it is made with, so MapLibre's own is left as it is.
    let blocking = (made.copy() as? URLSessionConfiguration) ?? made
    blocking.protocolClasses =
      [MapRequestBlocker.self]
      + (blocking.protocolClasses ?? []).filter { $0 != MapRequestBlocker.self }
    let session = URLSession(
      configuration: blocking, delegate: MapRequestRedirects(hook: self), delegateQueue: nil)
    redirecting = session
    redirectingConfiguration = made
    return session
  }

  // MARK: - MLNNetworkConfigurationDelegate

  func session(for configuration: MLNNetworkConfiguration) -> URLSession {
    if isHandedBack { return ownSession(for: configuration) }
    if let answered = handOn({ $0.session?(for: configuration) }) {
      lock.lock()
      let isForeign = answered !== redirecting
      isSessionForeign = isForeign
      lock.unlock()
      if isForeign { return answered }
    } else {
      lock.lock()
      isSessionForeign = false
      lock.unlock()
    }
    return ownSession(for: configuration)
  }

  func willSend(_ request: NSMutableURLRequest) -> NSMutableURLRequest {
    if isHandedBack { return request }
    let sending = handOn { $0.willSend?(request) } ?? request
    lock.lock()
    let isForeign = isSessionForeign
    lock.unlock()
    // A session the previous delegate answers takes the request's redirects where the hook never
    // sees them, so the hook sets nothing a redirect could carry to another host.
    guard !isForeign, let url = sending.url?.absoluteString else { return sending }
    sign(sending, at: url, asked: url)
    return sending
  }

  func didReceive(_ response: MLNNetworkResponse) -> MLNNetworkResponse {
    if isHandedBack { return response }
    let answered = handOn { $0.didReceive?(response) } ?? response
    if let answer = answered.response as? HTTPURLResponse, let url = answer.url?.absoluteString {
      let status = answer.statusCode
      let kept = unsign(url)
      if status >= Self.firstFailingStatus || Self.isKept(status) {
        let credit =
          (200...299).contains(status)
          ? TileJson.attribution(
            of: answered.data, type: answer.value(forHTTPHeaderField: "Content-Type"))
          : nil
        hear(
          Answer(url: kept?.asked ?? url, status: status, attribution: credit),
          signer: kept?.signer)
      }
    } else if let failure = answered.error as NSError?, let url = Self.failingAddress(of: failure) {
      let kept = unsign(url)
      if !(failure.domain == NSURLErrorDomain && failure.code == NSURLErrorCancelled) {
        hear(Answer(url: kept?.asked ?? url, status: nil), signer: kept?.signer)
      }
    }
    return answered
  }

  /// redirected answers the request a redirect from `previous` asks for: what the hook set on
  /// `previous` taken off, every credential header besides where it leads to another origin, and the
  /// headers of the rules held now at its own address set, with what the hook keeps of the request
  /// moved to the address the redirect leads to, which no answer at the address before follows: the
  /// address MapLibre asked for, the one kept for that address or that address itself, and the map
  /// whose rules give the request its headers there, or none.
  fileprivate func redirected(_ request: URLRequest, previous: URLRequest?) -> URLRequest {
    guard let redirect = (request as NSURLRequest).mutableCopy() as? NSMutableURLRequest else {
      return request
    }
    MapRequestRules.strip(redirect, following: previous)
    var asked: String?
    if let from = previous?.url?.absoluteString {
      asked = unsign(from)?.asked ?? from
    }
    if let url = redirect.url?.absoluteString {
      sign(redirect, at: url, asked: asked ?? url)
    }
    return redirect as URLRequest
  }

  /// firstFailingStatus is the least status of an answer that failed.
  private static let firstFailingStatus = 400

  /// isKept is whether `status` is an answer that keeps a resource: 200 to 299, or 304, which keeps
  /// the one MapLibre holds.
  private static func isKept(_ status: Int) -> Bool {
    (200...299).contains(status) || status == 304
  }

  /// failingAddress is the address a request that reached no answer was sent to, as its failure
  /// names it, or nil where it names none.
  private static func failingAddress(of failure: NSError) -> String? {
    if let url = failure.userInfo[NSURLErrorFailingURLErrorKey] as? URL {
      return url.absoluteString
    }
    return failure.userInfo[NSURLErrorFailingURLStringErrorKey] as? String
  }
}

/// MapRequestRedirects is the delegate of the session MapLibre's requests are sent through while a
/// map holds the hook: it answers a redirect with the request the hook gives its own address, and
/// nothing else. It is a task delegate and no data delegate, which MapLibre refuses.
private final class MapRequestRedirects: NSObject, URLSessionTaskDelegate {
  private weak var hook: MapRequestHook?

  init(hook: MapRequestHook) {
    self.hook = hook
  }

  func urlSession(
    _ session: URLSession, task: URLSessionTask,
    willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
    completionHandler: @escaping (URLRequest?) -> Void
  ) {
    let previous = task.currentRequest ?? task.originalRequest
    if let hook {
      completionHandler(hook.redirected(request, previous: previous))
      return
    }
    // No hook: what was set on the request is taken off all the same.
    guard let redirect = (request as NSURLRequest).mutableCopy() as? NSMutableURLRequest else {
      completionHandler(request)
      return
    }
    MapRequestRules.strip(redirect, following: previous)
    completionHandler(redirect as URLRequest)
  }
}

/// OldestFirst keeps a value for each of at most `limit` keys, forgetting the key set longest ago
/// first once a new one would pass the limit, as a request MapLibre withdrew is never answered and
/// what was kept for it would otherwise stay. Setting a key again makes it the newest.
struct OldestFirst<Value> {
  private var values: [String: (value: Value, order: Int)] = [:]
  /// order is each key in the order it was set, with the number it was set under; an entry whose
  /// number is not its key's any more is stale, and passed over.
  private var order: [(key: String, order: Int)] = []
  private var head = 0
  private var next = 0
  let limit: Int

  init(limit: Int) {
    self.limit = limit
  }

  /// count is how many keys hold a value.
  var count: Int { values.count }

  subscript(key: String) -> Value? {
    get { values[key]?.value }
    set {
      guard let newValue else {
        values[key] = nil
        return
      }
      next += 1
      values[key] = (newValue, next)
      order.append((key, next))
      while values.count > limit, head < order.count {
        let oldest = order[head]
        head += 1
        if values[oldest.key]?.order == oldest.order {
          values[oldest.key] = nil
        }
      }
      compact()
    }
  }

  /// remove forgets `key`, answering the value it held, or nil where it held none.
  mutating func remove(_ key: String) -> Value? {
    values.removeValue(forKey: key)?.value
  }

  /// removeAll forgets every key.
  mutating func removeAll() {
    values.removeAll(keepingCapacity: true)
    order.removeAll(keepingCapacity: true)
    head = 0
  }

  /// compact drops the entries of `order` passed over or stale once it holds twice the limit, so it
  /// never holds more than that, whatever was set and answered since: the live ones are at most
  /// the limit, so each compaction at least halves it.
  private mutating func compact() {
    guard order.count > 2 * limit else { return }
    order = order[head...].filter { values[$0.key]?.order == $0.order }
    head = 0
  }
}
