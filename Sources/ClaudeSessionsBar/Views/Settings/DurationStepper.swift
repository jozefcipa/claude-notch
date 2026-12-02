import SwiftUI

/// "5 s" with a compact stepper next to it.
struct DurationStepper: View {
  @Binding var seconds: Int
  let range: ClosedRange<Int>

  var body: some View {
    HStack(spacing: 8) {
      Text("\(seconds) s")
        .font(.system(size: 12, weight: .medium, design: .rounded).monospacedDigit())
        .foregroundStyle(Palette.cream.opacity(0.85))
      Stepper("Seconds", value: $seconds, in: range).labelsHidden()
    }
  }
}
