import Foundation
import QuartzCore

/// PlatformRequestHook answers the channel's request hook on iOS for one Flutter engine: it hands
/// `MapRequestHook` the rules of each of the engine's maps, lets go of them as each map goes, and
/// tells Dart what the hook heard for them, at most once a frame.
///
/// It decides nothing: the rules are Dart's, and so is what each answer means. Flutter hands it
/// every message on the main thread, where it tells Dart too; the hook wakes it from MapLibre's
/// threads, and it waits for the next frame the display draws before it drains what the hook heard,
/// so a storm of answers is one message a frame.
final class PlatformRequestHook: NSObject, MapRequestHostApi {
  private let flutter: MapRequestFlutterApi
  private var frame: CADisplayLink?
  private var isClosed = false
  /// listener is where the hook hands what it heard for this engine's maps, waking it on a thread
  /// of MapLibre's.
  private lazy var listener = MapRequestHook.Listener { [weak self] in
    DispatchQueue.main.async { self?.awaitFrame() }
  }

  init(flutter: MapRequestFlutterApi) {
    self.flutter = flutter
  }

  func setRules(map: Int64, credential: Int64, rules: [MapHeaderRuleMessage], reported: [String])
    throws
  {
    guard !isClosed else { return }
    MapRequestHook.shared.attach(
      listener: listener, map: map, credential: credential,
      rules: rules.map {
        MapRequestRule(pattern: $0.pattern, headers: $0.headers, blocks: $0.blocks)
      },
      reported: reported)
  }

  func release(map: Int64) throws {
    guard !isClosed else { return }
    MapRequestHook.shared.release(listener: listener, map: map)
  }

  func releaseAll() throws {
    guard !isClosed else { return }
    MapRequestHook.shared.releaseAll(listener: listener)
  }

  /// close lets go of the hook for every map of the engine and stops telling Dart, as the engine the
  /// plugin answers goes.
  func close() {
    isClosed = true
    MapRequestHook.shared.releaseAll(listener: listener)
    frame?.invalidate()
    frame = nil
  }

  private func awaitFrame() {
    guard frame == nil, !isClosed else { return }
    let link = CADisplayLink(target: self, selector: #selector(tell))
    link.add(to: .main, forMode: .common)
    frame = link
  }

  @objc private func tell() {
    frame?.invalidate()
    frame = nil
    guard !isClosed else { return }
    let answers = MapRequestHook.shared.drain(listener: listener)
    guard !answers.isEmpty else { return }
    flutter.answered(
      answers: answers.map {
        MapAnswerMessage(
          url: $0.url, status: $0.status.map(Int64.init), map: $0.map, credential: $0.credential,
          attribution: $0.attribution)
      }
    ) { _ in
      // Dart gone, or no map listening: what it was told is dropped, as an answer no map hears.
    }
  }
}
