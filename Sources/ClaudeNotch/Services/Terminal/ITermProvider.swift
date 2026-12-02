import AppKit

/// iTerm2: selects the window, tab and pane via AppleScript, matched by tty or, failing that,
/// the session UUID. The first focus makes macOS ask for permission to control iTerm2.
struct ITermProvider: TerminalProvider {
  let name = "iTerm"

  func canFocus(_ terminal: TerminalContext) -> Bool {
    terminal.program == "iTerm.app" && (validTTY(terminal) != nil || sessionID(terminal) != nil)
  }

  func focus(_ terminal: TerminalContext) {
    let tty = validTTY(terminal) ?? "", id = sessionID(terminal) ?? ""
    guard !tty.isEmpty || !id.isEmpty else { return }
    // tty and id are interpolated into AppleScript; validTTY / sessionID accept nothing but their exact shapes.
    let source = """
    tell application "iTerm2"
      repeat with w in windows
        repeat with t in tabs of w
          repeat with s in sessions of t
            if ("\(tty)" is not "" and tty of s is "\(tty)") or ("\(id)" is not "" and unique id of s is "\(id)") then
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
  private func validTTY(_ terminal: TerminalContext) -> String? {
    guard let tty = terminal.tty, tty.hasPrefix("/dev/ttys") else { return nil }
    let digits = tty.dropFirst("/dev/ttys".count)
    return !digits.isEmpty && digits.allSatisfy { $0.isASCII && $0.isNumber } ? tty : nil
  }

  /// `ITERM_SESSION_ID` is "w0t1p0:<uuid>"; the uuid is what AppleScript calls `unique id`.
  private func sessionID(_ terminal: TerminalContext) -> String? {
    guard let raw = terminal.env?["ITERM_SESSION_ID"] else { return nil }
    let id = String(raw.split(separator: ":").last ?? "")
    return UUID(uuidString: id) != nil ? id : nil
  }
}
