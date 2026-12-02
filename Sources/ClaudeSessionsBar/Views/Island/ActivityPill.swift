import SwiftUI

/// The expanded island: black rounded rectangle, pulsing border, session summary.
struct ActivityPill: View {
  let session: Session
  let extraActive: Int
  let pulse: Double

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: IslandLayout.cornerRadius, style: .continuous)
    let state = session.state
    let tint = state.tint
    ZStack {
      shape.fill(.black)
      shape.stroke(tint, lineWidth: 6).blur(radius: 7).opacity(pulse * 0.9)
      shape.stroke(tint.opacity(0.45 + 0.55 * pulse), lineWidth: 2)
      IslandContent(state: state, session: session, extraActive: extraActive)
    }
    .frame(width: IslandLayout.size.width, height: IslandLayout.size.height)
  }
}
