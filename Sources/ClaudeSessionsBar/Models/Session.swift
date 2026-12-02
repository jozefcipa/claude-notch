import Foundation

struct Session: Identifiable, Equatable {
  let id: String
  var state: SessionState
  var cwd: String
  var prompt: String
  var message: String
  var updatedAt: Date
  /// `$TERM_PROGRAM` of the terminal hosting the session ("iTerm.app", "Apple_Terminal", …).
  var terminal: String?
  var tty: String?
  var itermSessionID: String?

  /// Rows of iTerm2 sessions are clickable: they bring that session to the front.
  var canFocusITerm: Bool {
    terminal == "iTerm.app" && (tty != nil || itermSessionID != nil)
  }

  var project: String {
    cwd.isEmpty ? "Claude" : URL(fileURLWithPath: cwd).lastPathComponent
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
  var iterm: String?
  var tty: String?
  var terminal: String?
  var ts: Double

  func session(id: String) -> Session {
    Session(
      id: id,
      state: SessionState(rawValue: state) ?? .idle,
      cwd: cwd ?? "",
      prompt: prompt ?? "",
      message: message ?? "",
      updatedAt: Date(timeIntervalSince1970: ts),
      terminal: terminal,
      tty: tty,
      itermSessionID: iterm
    )
  }
}
