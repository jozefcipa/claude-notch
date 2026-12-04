import SwiftUI

/// What the expanded island shows below the notch: bot, project, state and a "+N" badge for other active sessions.
struct IslandContent: View {
  let state: SessionState
  let session: Session
  let extraActive: Int

  var body: some View {
    HStack(spacing: 10) {
      ClawdView(mood: state, width: 30)
      VStack(alignment: .leading, spacing: 1) {
        Text(session.project).font(.system(size: 12, weight: .semibold)).lineLimit(1)
        Text(session.statusText).font(.system(size: 10)).foregroundStyle(state.tint)
      }
      Spacer(minLength: 4)
      if let duration = session.duration {
        Text("took \(Self.format(duration))")
          .font(.system(size: 10))
          .foregroundStyle(Palette.cream.opacity(0.5))
      }
      if extraActive > 0 {
        Text("+\(extraActive)")
          .font(.system(size: 11, weight: .bold, design: .rounded))
          .padding(.horizontal, 7).padding(.vertical, 2)
          .background(state.tint.opacity(0.2), in: Capsule())
          .foregroundStyle(state.tint)
      }
    }
    .foregroundStyle(Palette.cream)
    .padding(.horizontal, 16)
    .frame(maxHeight: .infinity)
  }

  private static func format(_ duration: TimeInterval) -> String {
    let seconds = Int(duration)
    switch seconds {
    case ..<60: return "\(seconds)s"
    case ..<3600: return "\(seconds / 60)m \(seconds % 60)s"
    default: return "\(seconds / 3600)h \(seconds % 3600 / 60)m"
    }
  }
}
