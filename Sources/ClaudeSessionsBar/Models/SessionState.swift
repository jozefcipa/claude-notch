/// What a Claude Code session is doing, as reported by the hooks.
enum SessionState: String, CaseIterable {
  case idle, working, waiting, done, error

  var title: String {
    switch self {
    case .working: "Working…"
    case .waiting: "Waiting for input"
    case .done: "Done"
    case .error: "Error"
    case .idle: "Idle"
    }
  }

  /// Lower sorts first: sessions that need the user come before everything else.
  var priority: Int {
    switch self {
    case .error: 0
    case .waiting: 1
    case .working: 2
    case .done: 3
    case .idle: 4
    }
  }
}
