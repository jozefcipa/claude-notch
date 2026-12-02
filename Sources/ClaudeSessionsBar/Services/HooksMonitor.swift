import Foundation

/// Keeps `HooksInstaller.status` fresh so the UI can warn when the hooks are missing or outdated.
@MainActor
final class HooksMonitor: ObservableObject {
  static let shared = HooksMonitor()

  @Published private(set) var status = HooksInstaller.status

  private init() {
    HooksInstaller.syncScript()
    Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.refresh() }
    }
  }

  func refresh() {
    let current = HooksInstaller.status
    if current != status { status = current }
  }

  /// Runs the installer, then re-reads the status. Throws the installer's error.
  func perform(_ mode: HooksInstaller.Mode) throws {
    defer { refresh() }
    try HooksInstaller.run(mode)
  }
}
