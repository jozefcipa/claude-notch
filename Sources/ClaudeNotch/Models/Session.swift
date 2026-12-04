import Foundation

struct Session: Identifiable, Equatable {
  let id: String
  var state: SessionState
  var cwd: String
  var prompt: String
  var message: String
  var updatedAt: Date
  /// When the current run started (prompt submitted); a waiting pause doesn't reset it. `nil` for files from older hooks.
  var startedAt: Date?
  var terminal: TerminalContext?
  var git: GitInfo?

  /// Repo name when in a git checkout (the main repo's, even from a worktree), else the cwd's folder.
  var project: String {
    git?.repo ?? (cwd.isEmpty ? "Claude" : URL(fileURLWithPath: cwd).lastPathComponent)
  }

  /// How long the last run took, once it's done.
  var duration: TimeInterval? {
    state == .done ? startedAt.map { max(0, updatedAt.timeIntervalSince($0)) } : nil
  }

  /// One-line subtitle: Claude's own message while it waits or failed, otherwise the last prompt.
  var detail: String {
    hasMessage ? message : prompt
  }

  /// Status text for the island: the error reason if there is one, else the state's title.
  var statusText: String {
    state == .error && hasMessage ? message : state.title
  }

  private var hasMessage: Bool {
    (state == .waiting || state == .error) && !message.isEmpty
  }
}

/// On-disk shape of `~/.claude/session-states/<session_id>.json`, written by `hook.sh`.
struct SessionFile: Decodable {
  var state: String
  var cwd: String?
  var prompt: String?
  var message: String?
  var pid: Int32?
  var terminal: TerminalContext?
  var ts: Double
  var start: Double?

  func session(id: String) -> Session {
    Session(
      id: id,
      state: SessionState(rawValue: state) ?? .idle,
      cwd: cwd ?? "",
      prompt: prompt ?? "",
      message: message ?? "",
      updatedAt: Date(timeIntervalSince1970: ts),
      startedAt: start.map(Date.init(timeIntervalSince1970:)),
      terminal: terminal,
      git: cwd.flatMap(GitInfo.init(cwd:))
    )
  }
}
