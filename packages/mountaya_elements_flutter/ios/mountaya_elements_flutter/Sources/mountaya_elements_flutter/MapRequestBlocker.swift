import Foundation

/// MapRequestBlocker answers a request a rule of MapLibre's request hook blocks, which the hook marks
/// as it signs the request (`MapRequestRules.blocked`), with a failure, before the request touches
/// the network: it is the first protocol class of the session the hook answers MapLibre, so the
/// request is never sent, and the hook hears the failure, at the address the request was made to,
/// as a request that reached no answer. It answers no other request, which the classes after it and
/// the system's own load as ever.
final class MapRequestBlocker: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool {
    URLProtocol.property(forKey: MapRequestRules.blocked, in: request) != nil
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    var info: [String: Any] = [
      NSLocalizedDescriptionKey: "The map's credential could not be read: the request was not sent."
    ]
    if let url = request.url {
      info[NSURLErrorFailingURLErrorKey] = url
      info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString
    }
    client?.urlProtocol(
      self,
      didFailWithError: NSError(
        domain: NSURLErrorDomain, code: NSURLErrorUserAuthenticationRequired, userInfo: info))
  }

  override func stopLoading() {}
}
