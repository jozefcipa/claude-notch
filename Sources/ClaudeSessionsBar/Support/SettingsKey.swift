import Foundation

/// `UserDefaults` / `@AppStorage` keys and their defaults.
enum SettingsKey {
  static let island = "island"
  static let pillSeconds = "pillSeconds"
  static let outlineSeconds = "outlineSeconds"

  static let defaultPillSeconds = 5
  static let defaultOutlineSeconds = 10

  /// An integer setting, falling back to `fallback` when it was never set.
  static func seconds(_ key: String, default fallback: Int) -> TimeInterval {
    TimeInterval(UserDefaults.standard.object(forKey: key) as? Int ?? fallback)
  }
}
