import SwiftUI

/// Content of the menu-bar popover: header, session list, settings.
struct PopoverView: View {
  @ObservedObject var store: SessionStore
  @ObservedObject private var hooks = HooksMonitor.shared
  @State private var showSettings = false

  var body: some View {
    VStack(spacing: 0) {
      header
      HooksBanner(hooks: hooks)
      sessionList
      if showSettings { SettingsView().padding(.top, 8) }
      footer
    }
    .frame(width: 340)
    .foregroundStyle(Palette.cream)
    .background(Palette.ink)
    .preferredColorScheme(.dark)
    // The popover view outlives each opening, so collapse settings when the window closes (loses key).
    .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in
      showSettings = false
    }
  }

  private var header: some View {
    HStack(spacing: 10) {
      ClawdView(mood: .idle, width: 30, animated: false)
      VStack(alignment: .leading, spacing: 1) {
        Text("Claude sessions").font(.system(size: 14, weight: .semibold))
        Text(summary).font(.system(size: 11)).foregroundStyle(Palette.cream.opacity(0.55))
      }
      Spacer()
    }
    .padding(14)
  }

  private var summary: String {
    store.sessions.isEmpty ? "Nothing running" : "\(store.activeCount) active · \(store.sessions.count) total"
  }

  @ViewBuilder private var sessionList: some View {
    if store.sessions.isEmpty {
      Text("Start `claude` in a terminal and it shows up here.")
        .font(.system(size: 12)).foregroundStyle(Palette.cream.opacity(0.5))
        .padding(.vertical, 28)
    } else {
      if store.sessions.count > Self.visibleRows {
        // An invisible copy of the first rows sets the exact height; the scroll view fills it.
        rows(store.sessions.prefix(Self.visibleRows)).hidden()
          .overlay(ScrollView { rows(store.sessions[...]) })
      } else {
        rows(store.sessions[...])
      }
    }
  }

  private func rows(_ sessions: ArraySlice<Session>) -> some View {
    VStack(spacing: 8) {
      ForEach(sessions) { session in
        SessionRow(session: session) { store.remove(session) }
      }
    }
    .padding(.horizontal, 10)
  }

  private static let visibleRows = 4

  private var footer: some View {
    HStack {
      Button { withAnimation { showSettings.toggle() } } label: { Label("Settings", systemImage: "gearshape") }
      Spacer()
      Button("Quit") { NSApp.terminate(nil) }
    }
    .buttonStyle(.plain)
    .font(.system(size: 11))
    .foregroundStyle(Palette.cream.opacity(0.5))
    .padding(12)
  }
}
