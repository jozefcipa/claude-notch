import AppKit

/// Brings the terminal that hosts a Claude session to the front.
enum TerminalFocus {
  /// Selects the iTerm2 window, tab and pane of a session, matched by its tty or, failing that, its session UUID.
  /// The first call makes macOS ask for permission to control iTerm2.
  static func focusITerm(tty: String?, sessionID: String?) {
    // Both values are interpolated into AppleScript, so accept nothing but their exact shapes.
    let validTTY = tty.flatMap { Self.isTTYPath($0) ? $0 : nil } ?? ""
    let validID = sessionID.flatMap { UUID(uuidString: $0) != nil ? $0 : nil } ?? ""
    guard !validTTY.isEmpty || !validID.isEmpty else { return }
    let source = """
    tell application "iTerm2"
      repeat with w in windows
        repeat with t in tabs of w
          repeat with s in sessions of t
            if ("\(validTTY)" is not "" and tty of s is "\(validTTY)") or ("\(validID)" is not "" and unique id of s is "\(validID)") then
              tell w to select
              tell t to select
              tell s to select
              activate
              return
            end if
          end repeat
        end repeat
      end repeat
    end tell
    """
    var error: NSDictionary?
    NSAppleScript(source: source)?.executeAndReturnError(&error)
    if let error { NSLog("iTerm focus failed: %@", error) }
  }

  /// `/dev/ttysNNN` and nothing else.
  private static func isTTYPath(_ path: String) -> Bool {
    let prefix = "/dev/ttys"
    let digits = path.dropFirst(prefix.count)
    return path.hasPrefix(prefix) && !digits.isEmpty && digits.allSatisfy { $0.isASCII && $0.isNumber }
  }
}
