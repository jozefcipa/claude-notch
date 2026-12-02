import Foundation

/// Polls the hook-written state files and publishes the live session list plus what the notch should show.
@MainActor
final class SessionStore: ObservableObject {
  static let shared = SessionStore()

  @Published private(set) var sessions: [Session] = []
  /// What the notch island shows right now; `nil` means hidden.
  @Published private(set) var island: IslandDisplay?

  private let directory = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".claude/session-states", isDirectory: true)
  private let pollInterval: TimeInterval = 0.5
  /// Esc-interrupting Claude skips the Stop hook, so "working" this old is assumed to be idle.
  private let staleWorkingInterval: TimeInterval = 15 * 60
  /// Files we can't tie to a live process (no PID recorded) or can't parse are garbage after this long.
  private let orphanInterval: TimeInterval = 24 * 60 * 60
  private let junkInterval: TimeInterval = 60 * 60

  var activeCount: Int {
    sessions.filter { $0.state == .working || $0.state == .waiting }.count
  }

  private init() {
    reload()
    // ponytail: polling a tiny directory; switch to a DispatchSource if it ever shows up in a profile.
    Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.reload() }
    }
  }

  /// Deletes a session's state file. A session that is still running comes back on its next hook event.
  func remove(_ session: Session) {
    try? FileManager.default.removeItem(at: directory.appendingPathComponent("\(session.id).json"))
    reload()
  }

  func reload() {
    let now = Date()
    let loaded = readSessions(now: now)
    if loaded != sessions { sessions = loaded }
    let newIsland = islandDisplay(for: loaded, now: now)
    if newIsland != island { island = newIsland }
  }

  private func readSessions(now: Date) -> [Session] {
    let fileManager = FileManager.default
    let urls = (try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
    var result: [Session] = []
    for url in urls {
      guard url.pathExtension == "json",
            let data = try? Data(contentsOf: url),
            let file = try? JSONDecoder().decode(SessionFile.self, from: data) else {
        removeIfOlder(url, than: junkInterval, now: now) // corrupt JSON, leftover .tmp
        continue
      }
      if let pid = file.pid, Self.isDead(pid: pid) {
        try? fileManager.removeItem(at: url)
        continue
      }
      if file.pid == nil, now.timeIntervalSince1970 - file.ts > orphanInterval {
        try? fileManager.removeItem(at: url)
        continue
      }
      var session = file.session(id: url.deletingPathExtension().lastPathComponent)
      if session.state == .working, now.timeIntervalSince(session.updatedAt) > staleWorkingInterval {
        session.state = .idle
      }
      result.append(session)
    }
    return result.sorted {
      $0.state.priority != $1.state.priority ? $0.state.priority < $1.state.priority : $0.updatedAt > $1.updatedAt
    }
  }

  /// Error / waiting: pill for `pillSeconds`, then the outline until the session moves on.
  /// Done: pill, then outline for `outlineSeconds`, then hidden. Working: outline while it lasts.
  /// Pills beat outlines; among equals the most urgent session wins.
  private func removeIfOlder(_ url: URL, than interval: TimeInterval, now: Date) {
    let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
    if let modified, now.timeIntervalSince(modified) > interval { try? FileManager.default.removeItem(at: url) }
  }

  private func islandDisplay(for sessions: [Session], now: Date) -> IslandDisplay? {
    let pillSeconds = SettingsKey.seconds(SettingsKey.pillSeconds, default: SettingsKey.defaultPillSeconds)
    let outlineSeconds = SettingsKey.seconds(SettingsKey.outlineSeconds, default: SettingsKey.defaultOutlineSeconds)
    var best: (display: IslandDisplay, rank: Int)?
    for session in sessions {
      let age = now.timeIntervalSince(session.updatedAt)
      let isPill: Bool
      switch session.state {
      case .idle: continue
      case .working: isPill = false
      case .waiting, .error: isPill = age < pillSeconds
      case .done:
        guard age < pillSeconds + outlineSeconds else { continue }
        isPill = age < pillSeconds
      }
      let rank = (isPill ? 0 : 10) + session.state.priority
      if best == nil || rank < best!.rank { best = (IslandDisplay(session: session, isPill: isPill), rank) }
    }
    return best?.display
  }

  /// The `claude` process exited without firing SessionEnd (crash, kill -9, closed terminal).
  private static func isDead(pid: Int32) -> Bool {
    kill(pid, 0) != 0 && errno == ESRCH
  }
}
