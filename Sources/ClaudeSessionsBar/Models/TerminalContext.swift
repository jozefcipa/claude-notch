/// Where a session's terminal lives, as captured by the hook. Provider-agnostic: each
/// `TerminalProvider` picks out what it needs (tty, a few well-known env vars).
struct TerminalContext: Equatable, Decodable {
  /// `$TERM_PROGRAM`, e.g. "iTerm.app" or "Apple_Terminal".
  var program: String?
  /// `/dev/ttysNNN` of the `claude` process.
  var tty: String?
  /// Terminal-specific variables such as `ITERM_SESSION_ID`.
  var env: [String: String]?
}
