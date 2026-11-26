import Foundation

/// MapRequestRule is a rule as Dart hands it: the requests whose address its pattern finds, none
/// where the platform cannot read the pattern, the headers each is given, and whether it blocks
/// them, a request it finds never sent.
struct MapRequestRule {
  let pattern: NSRegularExpression?
  let headers: [String: String]
  let blocks: Bool

  init(pattern: String, headers: [String: String], blocks: Bool = false) {
    self.pattern = try? NSRegularExpression(pattern: pattern)
    self.headers = headers
    self.blocks = blocks
  }

  /// finds is whether the rule's pattern finds `url`.
  func finds(_ url: String) -> Bool {
    guard let pattern else { return false }
    return pattern.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)) != nil
  }
}

/// MapRequestRules reads the rules of every map holding MapLibre's request hook, each map's in a
/// list of its own, the maps in the order each first held the hook. It decides nothing: it applies
/// what Dart wrote, and takes off a redirect what it set on the request the redirect follows.
enum MapRequestRules {
  /// credentialHeaders is every header a credential travels in, which no redirect to another
  /// origin carries, whoever set it: the key, the session token, the share token, the visitor's
  /// cookie and an app's own authorization.
  static let credentialHeaders = [
    "X-API-Key", "X-Session-Token", "X-Share-Token", "Cookie", "Authorization",
  ]

  /// setHeaders is the key a request carries the names of the headers the hook set on it under,
  /// which never leaves the process.
  private static let setHeaders = "com.mountaya.flutter.elements.request-hook.set"

  /// ownHeaders is the key a request carries, under, the values the headers the hook set held
  /// before it set them, which never leaves the process.
  private static let ownHeaders = "com.mountaya.flutter.elements.request-hook.own"

  /// blocked is the key a request a rule blocks carries, which `MapRequestBlocker` answers with a
  /// failure before the request touches the network, and which never leaves the process.
  static let blocked = "com.mountaya.flutter.elements.request-hook.blocked"

  /// headers answers the headers a request to `url` is given: those of the rules of the map that
  /// held the hook last among those one of whose rules finds `url`, each of its rules finding it in
  /// order, a later rule's header over an earlier one's, or nil where no map's rule finds it.
  static func headers(for url: String, in maps: [[MapRequestRule]]) -> [String: String]? {
    guard let winner = winner(for: url, in: maps) else { return nil }
    return headers(for: url, of: maps[winner])
  }

  /// headers answers the headers `rules`, one map's, give a request to `url`: each of its rules
  /// finding it in order, a later rule's header over an earlier one's.
  static func headers(for url: String, of rules: [MapRequestRule]) -> [String: String] {
    var headers: [String: String] = [:]
    for rule in rules where rule.finds(url) {
      for (name, value) in rule.headers {
        // Header names are read without regard to case, so a later rule's spelling replaces an
        // earlier one's rather than standing beside it.
        if let held = headers.keys.first(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
          headers.removeValue(forKey: held)
        }
        headers[name] = value
      }
    }
    return headers
  }

  /// blocks tells whether one of `rules`, one map's, finding `url` blocks it.
  static func blocks(_ url: String, of rules: [MapRequestRule]) -> Bool {
    rules.contains { $0.blocks && $0.finds(url) }
  }

  /// winner answers the index in `maps` of the map that held the hook last among those one of whose
  /// rules finds `url`, whose rules give a request to it its headers, or nil where none does.
  static func winner(for url: String, in maps: [[MapRequestRule]]) -> Int? {
    maps.lastIndex(where: { rules in rules.contains(where: { $0.finds(url) }) })
  }

  /// sign sets `headers` on `request`, in place, and records on it which it set and the values
  /// those held before, which a redirect from it takes off and gives back (`strip`); where
  /// `isBlocked`, it marks the request one a rule blocks, which is never sent.
  static func sign(
    _ request: NSMutableURLRequest, with headers: [String: String], isBlocked: Bool = false
  ) {
    if isBlocked {
      URLProtocol.setProperty(true, forKey: blocked, in: request)
    } else {
      URLProtocol.removeProperty(forKey: blocked, in: request)
    }
    var own: [String: String] = [:]
    for name in headers.keys {
      if let value = request.value(forHTTPHeaderField: name) {
        own[name] = value
      }
    }
    for (name, value) in headers {
      request.setValue(value, forHTTPHeaderField: name)
    }
    URLProtocol.setProperty(Array(headers.keys), forKey: setHeaders, in: request)
    URLProtocol.setProperty(own, forKey: ownHeaders, in: request)
  }

  /// strip takes off `redirect`, in place, what the hook set on `previous`, the request it
  /// follows, giving each header the value it held before, and every credential header besides
  /// where the redirect leads to another origin than `previous` was sent to, or where `previous`
  /// is unknown: a credential never follows a redirect to another host, whatever the hook holds
  /// now. The redirect's own record is written as it is signed.
  static func strip(_ redirect: NSMutableURLRequest, following previous: URLRequest?) {
    let set = previous.flatMap { URLProtocol.property(forKey: setHeaders, in: $0) as? [String] } ?? []
    let own =
      previous.flatMap { URLProtocol.property(forKey: ownHeaders, in: $0) as? [String: String] }
      ?? [:]
    for name in set {
      redirect.setValue(value(of: name, in: own), forHTTPHeaderField: name)
    }
    if !isSameOrigin(previous?.url, redirect.url) {
      for name in credentialHeaders {
        redirect.setValue(nil, forHTTPHeaderField: name)
      }
    }
    URLProtocol.removeProperty(forKey: setHeaders, in: redirect)
    URLProtocol.removeProperty(forKey: ownHeaders, in: redirect)
    URLProtocol.removeProperty(forKey: blocked, in: redirect)
  }

  /// isSameOrigin tells whether `first` and `second` are one origin: one scheme, one host and one
  /// port, the scheme's own where none is written, read without regard to case. Nil is no origin.
  static func isSameOrigin(_ first: URL?, _ second: URL?) -> Bool {
    guard let first, let second,
      let scheme = first.scheme?.lowercased(), scheme == second.scheme?.lowercased(),
      let host = first.host?.lowercased(), host == second.host?.lowercased()
    else { return false }
    return port(of: first, scheme: scheme) == port(of: second, scheme: scheme)
  }

  /// port is the port `url` is reached at: the one it writes, or its scheme's own.
  private static func port(of url: URL, scheme: String) -> Int? {
    if let port = url.port { return port }
    switch scheme {
    case "http": return 80
    case "https": return 443
    default: return nil
    }
  }

  /// value is the value `headers` give the header `name`, its name read without regard to case.
  private static func value(of name: String, in headers: [String: String]) -> String? {
    headers.first { $0.key.caseInsensitiveCompare(name) == .orderedSame }?.value
  }
}
