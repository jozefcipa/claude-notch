import SwiftUI

/// Shown at the top of the popover while the Claude Code hooks are missing or outdated.
struct HooksBanner: View {
  @ObservedObject var hooks: HooksMonitor
  @State private var errorMessage = ""

  var body: some View {
    if hooks.status != .installed {
      VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 10) {
          Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Palette.amber)
          Text(hooks.status == .missing
               ? "Claude Code hooks aren't installed, so sessions can't be tracked."
               : "Claude Code hooks are out of date; the Error state needs the update.")
            .font(.system(size: 12))
            .fixedSize(horizontal: false, vertical: true)
          Spacer(minLength: 4)
          Button(hooks.status == .missing ? "Install" : "Update") { install() }
            .fixedSize()
        }
        if !errorMessage.isEmpty {
          Text(errorMessage).font(.system(size: 10)).foregroundStyle(Palette.amber)
        }
      }
      .padding(12)
      .background(Palette.amber.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
      .overlay(RoundedRectangle(cornerRadius: 12).stroke(Palette.amber.opacity(0.4), lineWidth: 1))
      .padding(.horizontal, 10)
      .padding(.bottom, 8)
    }
  }

  private func install() {
    do {
      try hooks.perform(.install)
      errorMessage = ""
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}
