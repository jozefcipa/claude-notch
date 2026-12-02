import SwiftUI

struct SettingsView: View {
  @AppStorage(SettingsKey.island) private var islandEnabled = true
  @AppStorage(SettingsKey.pillSeconds) private var pillSeconds = SettingsKey.defaultPillSeconds
  @AppStorage(SettingsKey.outlineSeconds) private var outlineSeconds = SettingsKey.defaultOutlineSeconds
  @State private var launchAtLogin = LaunchAtLogin.isEnabled
  @ObservedObject private var hooks = HooksMonitor.shared
  @State private var errorMessage = ""

  var body: some View {
    VStack(spacing: 0) {
      SettingRow(title: "Launch at login") {
        Toggle("Launch at login", isOn: launchAtLoginBinding)
      }
      SettingDivider()
      SettingRow(title: "Live activity", hint: "Show what Claude is doing under the notch") {
        Toggle("Live activity", isOn: $islandEnabled)
      }
      Group {
        SettingDivider()
        SettingRow(title: "Activity pill", hint: "How long it stays before shrinking to an outline") {
          DurationStepper(seconds: $pillSeconds, range: 2...30)
        }
        SettingDivider()
        SettingRow(title: "Outline", hint: "How long it lingers after a session finishes") {
          DurationStepper(seconds: $outlineSeconds, range: 0...120)
        }
      }
      .disabled(!islandEnabled)
      .opacity(islandEnabled ? 1 : 0.4)
      SettingDivider()
      SettingRow(title: "Claude Code hooks", hint: hooksStatus.text) {
        Button(hooks.status == .installed ? "Remove" : hooks.status == .outdated ? "Update" : "Install") { toggleHooks() }
          .controlSize(.small)
      }
      if !errorMessage.isEmpty {
        Text(errorMessage)
          .font(.system(size: 10)).foregroundStyle(Palette.amber)
          .padding(.horizontal, 14).padding(.bottom, 10)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .toggleStyle(.switch)
    .labelsHidden()
    .controlSize(.small)
    .tint(Palette.orange)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Palette.panel)
  }

  private var hooksStatus: (text: String, ok: Bool) {
    switch hooks.status {
    case .installed: ("Installed", true)
    case .outdated: ("Outdated, update to enable the Error state", false)
    case .missing: ("Not installed, sessions can't be tracked", false)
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

  private func toggleHooks() {
    do {
      try hooks.perform(hooks.status == .installed ? .remove : .install)
      errorMessage = ""
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}
