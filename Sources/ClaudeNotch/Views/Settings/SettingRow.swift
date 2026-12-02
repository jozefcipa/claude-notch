import SwiftUI

/// One line of the settings list: title (+ optional hint) on the left, its control on the right.
struct SettingRow<Control: View>: View {
  let title: String
  var hint: String?
  var badge: (text: String, tint: Color)?
  @ViewBuilder var control: Control

  var body: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 2) {
        HStack(spacing: 6) {
          Text(title).font(.system(size: 12.5, weight: .medium))
          if let badge { StatusPill(text: badge.text, tint: badge.tint) }
        }
        if let hint {
          Text(hint)
            .font(.system(size: 10.5))
            .foregroundStyle(Palette.cream.opacity(0.5))
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      Spacer(minLength: 8)
      control
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 9)
  }
}

/// Hairline between settings rows.
struct SettingDivider: View {
  var body: some View {
    Rectangle().fill(Palette.cream.opacity(0.07)).frame(height: 1).padding(.leading, 14)
  }
}
