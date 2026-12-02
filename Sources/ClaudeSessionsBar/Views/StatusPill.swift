import SwiftUI

/// Small tinted capsule label ("Done", "Installed", …).
struct StatusPill: View {
  let text: String
  let tint: Color

  var body: some View {
    Text(text)
      .font(.system(size: 10, weight: .semibold))
      .padding(.horizontal, 8).padding(.vertical, 3)
      .background(tint.opacity(0.18), in: Capsule())
      .foregroundStyle(tint)
  }
}
