import SwiftUI

/// The 16x10-unit pixel bot, with 2 units of headroom for a raised arm.
enum ClawdSprite {
  /// Sprite grid size in units, including the headroom.
  static let aspectRatio: CGFloat = 12.0 / 16.0

  private enum ArmPosition { case down, mid, raised }

  private struct Pose {
    var yOffset = 0.0
    var liftedLegs = 0 // 0 = standing, 1 / 2 = which diagonal pair is lifted
    var leftArm = ArmPosition.down
    var rightArm = ArmPosition.down
    var happyEyes = false
    var crossedEyes = false
    var blinking = false

    init(mood: SessionState, time t: Double) {
      let step = Int(t * (mood == .working ? 6 : 4)) % 2
      switch mood {
      case .working:
        yOffset = step == 0 ? 0 : -0.4
        liftedLegs = step + 1
        leftArm = step == 0 ? .down : .mid
        rightArm = step == 0 ? .mid : .down
      case .waiting:
        yOffset = -abs(sin(t * 7))
        rightArm = step == 0 ? .raised : .mid
      case .done:
        yOffset = -abs(sin(t * 5)) * 0.6
        leftArm = .raised
        rightArm = .raised
        happyEyes = true
      case .error:
        yOffset = 0.5 + 0.1 * sin(t * 3) // slumped, trembling slightly
        crossedEyes = true
      case .idle:
        blinking = t.truncatingRemainder(dividingBy: 3.5) < 0.15
      }
    }
  }

  /// - Parameter mono: draw a template silhouette (eyes cut out) for the menu bar.
  static func draw(in context: inout GraphicsContext, unit u: CGFloat, mood: SessionState, time: Double, mono: Bool = false) {
    let pose = Pose(mood: mood, time: time)
    let bodyColor = mono ? Color.black : Palette.orange
    let eyeColor = mono ? Color.black : Palette.ink

    func fill(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: Color, clear: Bool = false) {
      var layer = context
      if clear { layer.blendMode = .clear }
      let rect = CGRect(x: x * u, y: (y + 2 + pose.yOffset) * u, width: w * u, height: h * u)
      layer.fill(Path(rect), with: .color(color))
    }

    func arm(x: Double, _ position: ArmPosition) {
      switch position {
      case .raised: fill(x, -2, 2, 6, bodyColor)
      case .mid: fill(x, 3, 2, 2, bodyColor)
      case .down: fill(x, 4, 2, 2, bodyColor)
      }
    }

    fill(2, 0, 12, 8, bodyColor)
    arm(x: 0, pose.leftArm)
    arm(x: 14, pose.rightArm)

    for (index, column) in [3.0, 5, 10, 12].enumerated() {
      let lifted = pose.liftedLegs != 0 && (pose.liftedLegs == 1 ? index % 2 == 0 : index % 2 == 1)
      fill(column, 8, 1, lifted ? 1 : 2, bodyColor)
    }

    for x in [4.0, 11] {
      if mono {
        fill(x, 2, 1, 2, eyeColor, clear: true)
      } else if pose.crossedEyes { // x x
        for i in 0..<3 {
          let d = Double(i) * 0.5
          fill(x - 0.5 + d, 2 + d, 0.5, 0.5, eyeColor)
          fill(x + 0.5 - d, 2 + d, 0.5, 0.5, eyeColor)
        }
      } else if pose.happyEyes { // ^ ^
        fill(x - 0.5, 3, 0.5, 0.5, eyeColor)
        fill(x, 2.5, 1, 0.5, eyeColor)
        fill(x + 1, 3, 0.5, 0.5, eyeColor)
      } else if pose.blinking {
        fill(x, 3.2, 1, 0.5, eyeColor)
      } else {
        fill(x, 2, 1, 2, eyeColor)
      }
    }
  }
}
