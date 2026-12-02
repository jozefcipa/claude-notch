/// A terminal app that can bring one of its sessions to the front.
/// To support another terminal: implement this and add it to `TerminalFocus.providers`.
protocol TerminalProvider {
  /// Shown in the row tooltip: "Open in <name>".
  var name: String { get }
  /// Can this provider find the session behind `terminal`?
  func canFocus(_ terminal: TerminalContext) -> Bool
  func focus(_ terminal: TerminalContext)
}

/// Registry of terminal providers; the first one that claims a session handles it.
enum TerminalFocus {
  static let providers: [any TerminalProvider] = [ITermProvider()]

  static func provider(for terminal: TerminalContext?) -> (any TerminalProvider)? {
    guard let terminal else { return nil }
    return providers.first { $0.canFocus(terminal) }
  }
}
