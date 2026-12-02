import SwiftUI

struct SettingsView: View {
  @AppStorage(SettingsKey.island) private var islandEnabled = true
  @AppStorage(SettingsKey.pillSeconds) private var pillSeconds = SettingsKey.defaultPillSeconds
  @AppStorage(SettingsKey.outlineSeconds) private var outlineSeconds = SettingsKey.defaultOutlineSeconds
  @State private var launchAtLogin = LaunchAtLogin.isEnabled
  @ObservedObject private var hooks = HooksMonitor.shared
  @State private var errorMessage = ""

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Toggle("Launch at login", isOn: launchAtLoginBinding)
      liveActivityRow
      hooksRow
      if !errorMessage.isEmpty {
        Text(errorMessage).font(.system(size: 10)).foregroundStyle(Palette.amber)
      }
    }
    .toggleStyle(.switch)
    .tint(Palette.orange)
    .font(.system(size: 12))
    .padding(14)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Palette.panel)
  }

  /// "[on] Live activity for [5 s] then outline for [10 s]": the switch and its timing read as one sentence.
  private var liveActivityRow: some View {
    HStack(spacing: 6) {
      Toggle("Live activity", isOn: $islandEnabled)
        .labelsHidden()
        .controlSize(.small)
      Group {
        Text("Live activity for")
        Stepper("\(pillSeconds) s", value: $pillSeconds, in: 2...30)
        Text("then outline for")
        Stepper("\(outlineSeconds) s", value: $outlineSeconds, in: 0...120)
      }
      .opacity(islandEnabled ? 1 : 0.4)
      .disabled(!islandEnabled)
    }
    .lineLimit(1)
    .minimumScaleFactor(0.85)
  }

  private var hooksRow: some View {
    HStack {
      Text("Claude Code hooks: \(hooksLabel)")
      Spacer()
      Button(hooks.status == .installed ? "Remove" : "Install") { toggleHooks() }
    }
  }

  private var launchAtLoginBinding: Binding<Bool> {
    Binding(
      get: { launchAtLogin },
      set: { enabled in
        do {
          try LaunchAtLogin.set(enabled)
          errorMessage = ""
        } catch {
          errorMessage = "Login item: \(error.localizedDescription) (run the app from /Applications)"
        }
        launchAtLogin = LaunchAtLogin.isEnabled
      }
    )
  }

  private var hooksLabel: String {
    switch hooks.status {
    case .installed: "installed"
    case .outdated: "outdated"
    case .missing: "not installed"
    }
  }

  private func toggleHooks() {
    do {
      try hooks.perform(hooks.status == .installed ? .remove : .install)
      errorMessage = ""
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}
