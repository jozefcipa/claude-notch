import CoreGraphics

/// Geometry of the notch island: a rounded rectangle hanging just below the notch / menu bar.
enum IslandLayout {
  static let size = CGSize(width: 250, height: 46)
  static let cornerRadius: CGFloat = 20
  /// Space between the bottom of the menu bar and the island.
  static let topGap: CGFloat = 4
  /// Transparent margin around the island so the glow isn't clipped.
  static let glowPadding: CGFloat = 16
}
