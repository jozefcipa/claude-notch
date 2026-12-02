import Combine

/// UI state of the island that isn't derived from sessions.
@MainActor
final class IslandModel: ObservableObject {
  /// The user hovered the island away: only the pulsing notch outline stays until the next activity.
  @Published var isCollapsed = false
}
