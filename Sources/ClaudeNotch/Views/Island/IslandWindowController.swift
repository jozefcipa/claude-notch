import AppKit
import Combine
import SwiftUI

/// Owns the click-through borderless panel over the notch, and hides the pill when the pointer hovers it.
@MainActor
final class IslandWindowController {
  private let panel: NSPanel
  private let store: SessionStore
  private let model = IslandModel()
  private var pillFrame = CGRect.null // in screen coordinates, for hover hit-testing
  private var cancellables: Set<AnyCancellable> = []

  init(store: SessionStore) {
    self.store = store
    panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.level = .statusBar
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.ignoresMouseEvents = true // purely visual; clicks go to whatever is underneath
    panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
    place()
    panel.orderFrontRegardless()
    observe()
  }

  private func observe() {
    NotificationCenter.default.addObserver(
      forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
    ) { [weak self] _ in
      MainActor.assumeIsolated { self?.place() }
    }
    // Any session state change is new activity: bring the pill back.
    store.$sessions.dropFirst().sink { [weak self] _ in self?.model.isCollapsed = false }.store(in: &cancellables)
    // The panel is click-through, so watch the pointer globally (no permission needed for mouse movement).
    NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
      MainActor.assumeIsolated { self?.pointerMoved() }
    }
    NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
      MainActor.assumeIsolated { self?.pointerMoved() }
      return event
    }
  }

  private func pointerMoved() {
    guard store.island?.isPill == true, !model.isCollapsed, pillFrame.contains(NSEvent.mouseLocation) else { return }
    model.isCollapsed = true
  }

  private func place() {
    guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
    let padding = IslandLayout.glowPadding
    let pill = IslandLayout.size
    var notch = Self.notch(on: screen)
    // Whole points everywhere, otherwise one edge of the 2 pt outline lands on a half pixel and looks thinner.
    notch.size.width = (notch.size.width / 2).rounded() * 2
    notch.centerX = notch.centerX.rounded()
    let width = max(pill.width, notch.size.width)
    let height = notch.size.height + IslandLayout.topGap + pill.height

    panel.contentView = NSHostingView(
      rootView: IslandView(store: store, model: model, notchSize: notch.size).padding(.horizontal, padding).padding(.bottom, padding)
    )
    panel.setFrame(
      CGRect(x: notch.centerX - width / 2 - padding, y: screen.frame.maxY - height - padding,
             width: width + 2 * padding, height: height + padding),
      display: true
    )
    pillFrame = CGRect(x: notch.centerX - pill.width / 2, y: screen.frame.maxY - height,
                       width: pill.width, height: pill.height)
  }

  /// Notch size and horizontal center; a virtual pill at screen center on displays without a notch.
  private static func notch(on screen: NSScreen) -> (size: CGSize, centerX: CGFloat) {
    guard screen.safeAreaInsets.top > 0,
          let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea else {
      return (CGSize(width: 140, height: NSStatusBar.system.thickness), screen.frame.midX)
    }
    return (CGSize(width: right.minX - left.maxX, height: screen.safeAreaInsets.top), (left.maxX + right.minX) / 2)
  }
}
