import SwiftUI

/// The animated bot; its pose follows the session state.
struct ClawdView: View {
  var mood: SessionState
  var width: CGFloat = 32

  var body: some View {
    TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
      Canvas { context, size in
        ClawdSprite.draw(in: &context, unit: size.width / 16, mood: mood,
                         time: timeline.date.timeIntervalSinceReferenceDate)
      }
    }
    .frame(width: width, height: width * ClawdSprite.aspectRatio)
  }
}
