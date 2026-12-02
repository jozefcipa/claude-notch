import SwiftUI

/// The bot; its pose follows the session state. Pass `animated: false` for a still, neutral logo.
struct ClawdView: View {
  var mood: SessionState
  var width: CGFloat = 32
  var animated = true

  var body: some View {
    Group {
      if animated {
        TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
          sprite(at: timeline.date.timeIntervalSinceReferenceDate)
        }
      } else {
        sprite(at: 1) // a time at which the idle pose isn't mid-blink
      }
    }
    .frame(width: width, height: width * ClawdSprite.aspectRatio)
  }

  private func sprite(at time: Double) -> some View {
    Canvas { context, size in
      ClawdSprite.draw(in: &context, unit: size.width / 16, mood: mood, time: time)
    }
  }
}
