import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  private var island: IslandWindowController?

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    island = IslandWindowController(store: .shared)
  }
}
