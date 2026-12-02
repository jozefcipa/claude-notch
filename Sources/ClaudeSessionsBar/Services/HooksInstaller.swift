import Foundation

/// Adds / removes the Claude Code hooks by running the bundled `install-hooks.sh`.
enum HooksInstaller {
  enum Mode: String { case install, remove }

  enum Failure: LocalizedError {
    case scriptMissing
    case scriptFailed(String)

    var errorDescription: String? {
      switch self {
      case .scriptMissing: "install-hooks.sh is not bundled; run ./install-hooks.sh from the repo."
      case .scriptFailed(let output): output.isEmpty ? "install-hooks.sh failed." : output
      }
    }
  }

  enum Status { case installed, outdated, missing }

  private static let marker = "sessions-bar-hook.sh"
  /// Hook events `install-hooks.sh` registers; keep in sync with it.
  private static let requiredEvents = [
    "SessionStart", "UserPromptSubmit", "PostToolUse", "PreToolUse", "Notification", "Stop", "StopFailure", "SessionEnd",
  ]
  private static let home = URL(fileURLWithPath: NSHomeDirectory())

  /// Reads `~/.claude/settings.json`: all events wired and the script present = installed;
  /// some = outdated (an older version of the app installed fewer hooks); none = missing.
  static var status: Status {
    let script = home.appendingPathComponent(".claude/hooks/sessions-bar-hook.sh").path
    guard FileManager.default.isExecutableFile(atPath: script),
          let data = try? Data(contentsOf: home.appendingPathComponent(".claude/settings.json")),
          let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let hooks = root["hooks"] as? [String: Any] else { return .missing }
    let wired = requiredEvents.filter { event in
      guard let entries = hooks[event], let json = try? JSONSerialization.data(withJSONObject: entries) else { return false }
      return String(decoding: json, as: UTF8.self).contains(marker)
    }
    switch wired.count {
    case requiredEvents.count: return .installed
    case 0: return .missing
    default: return .outdated
    }
  }

  static func run(_ mode: Mode) throws {
    guard let script = Bundle.main.path(forResource: "install-hooks", ofType: "sh") else {
      throw Failure.scriptMissing
    }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/sh")
    process.arguments = [script, mode.rawValue]
    let errorPipe = Pipe()
    process.standardError = errorPipe
    process.standardOutput = FileHandle.nullDevice
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
      let output = String(decoding: errorPipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
      throw Failure.scriptFailed(output.trimmingCharacters(in: .whitespacesAndNewlines))
    }
  }
}
