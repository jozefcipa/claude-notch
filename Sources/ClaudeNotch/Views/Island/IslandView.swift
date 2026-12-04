import SwiftUI

/// The notch "live activity": a pulsing activity pill under the notch that collapses to a notch outline on hover.
struct IslandView: View {
  @ObservedObject var store: SessionStore
  @ObservedObject var model: IslandModel
  /// Size of the notch (or the virtual pill on screens without one); the pill hangs below it.
  let notchSize: CGSize
  @AppStorage(SettingsKey.island) private var enabled = true
  /// Last visible display, kept so the island can fade out instead of vanishing (and the timeline keeps ticking meanwhile).
  @State private var last: IslandDisplay?
  @State private var fading = false

  var body: some View {
    let display = enabled ? store.island : nil
    let shown = display ?? last
    TimelineView(.animation(paused: display == nil && !fading)) { timeline in
      let state = shown?.state
      let pulse = Self.pulse(for: state, at: timeline.date)
      let isExpanded = display?.isPill == true && !model.isCollapsed
      let isOutlined = display != nil && !isExpanded
      ZStack(alignment: .top) {
        NotchOutline(size: notchSize, tint: (state ?? .working).tint, pulse: pulse)
          .opacity(isOutlined ? 1 : 0)
          .animation(.easeInOut(duration: 0.4), value: isOutlined)
        if let shown {
          ActivityPill(session: shown.session, extraActive: max(0, store.activeCount - 1), pulse: pulse)
            .padding(.top, notchSize.height + IslandLayout.topGap)
            .scaleEffect(isExpanded ? 1 : 0.6, anchor: .top)
            .opacity(isExpanded ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: isExpanded)
        }
      }
    }
    .onChange(of: display, initial: true) { _, new in
      if let new {
        last = new
      } else {
        fading = true
        Task {
          try? await Task.sleep(for: .milliseconds(450))
          fading = false
        }
      }
    }
  }

  /// 0...1 brightness: waiting pulses fast, working slow, done holds steady.
  private static func pulse(for state: SessionState?, at date: Date) -> Double {
    if state == .done { return 0.8 }
    let hertz = state == .waiting || state == .error ? 1.6 : 0.8
    return 0.5 + 0.5 * sin(date.timeIntervalSinceReferenceDate * 2 * .pi * hertz)
  }
}
