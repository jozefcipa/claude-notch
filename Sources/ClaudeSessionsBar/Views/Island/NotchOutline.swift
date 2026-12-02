import SwiftUI

/// Pulsing border hugging the notch; what remains after the island is hovered away.
struct NotchOutline: View {
  let size: CGSize
  let tint: Color
  let pulse: Double

  var body: some View {
    let shape = UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10, style: .continuous)
    ZStack {
      shape.stroke(tint, lineWidth: 5).blur(radius: 6).opacity(pulse * 0.9)
      shape.stroke(tint.opacity(0.45 + 0.55 * pulse), lineWidth: 2)
    }
    .frame(width: size.width, height: size.height)
  }
}
