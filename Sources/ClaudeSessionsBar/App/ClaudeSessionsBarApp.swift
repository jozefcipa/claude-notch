import SwiftUI

@main
struct ClaudeSessionsBarApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
  @ObservedObject private var store = SessionStore.shared

  var body: some Scene {
    MenuBarExtra {
      PopoverView(store: store)
    } label: {
      Image(nsImage: MenuBarIcon.image)
      if store.activeCount > 0 { Text("\(store.activeCount)") }
    }
    .menuBarExtraStyle(.window)
  }
}
