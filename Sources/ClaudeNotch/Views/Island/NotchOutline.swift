import SwiftUI

/// Pulsing border hugging the notch; what remains after the island is hovered away.
struct NotchOutline: View {
  let size: CGSize
  let tint: Color
  let pulse: Double

  var body: some View {
    let shape = UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10, style: .continuous)
    // The blur sits inside a larger frame (then the layout size is restored), so it can't be clipped to the notch rect.
    let margin: CGFloat = 24
    ZStack {
      shape.stroke(tint, lineWidth: 5)
        .frame(width: size.width, height: size.height)
        .padding(margin)
        .blur(radius: 6)
        .opacity(pulse * 0.9)
        .padding(-margin)
      shape.stroke(tint.opacity(0.45 + 0.55 * pulse), lineWidth: 2)
        .frame(width: size.width, height: size.height)
    }
  }
}
