import SwiftUI

/// Claude brand colors.
enum Palette {
  static let orange = Color(red: 0xD9 / 255, green: 0x77 / 255, blue: 0x57 / 255)
  static let amber = Color(red: 0xF2 / 255, green: 0xB2 / 255, blue: 0x4E / 255)
  static let red = Color(red: 0xE5 / 255, green: 0x5A / 255, blue: 0x4B / 255)
  static let green = Color(red: 0x8F / 255, green: 0xC0 / 255, blue: 0x8A / 255)
  static let cream = Color(red: 0xF0 / 255, green: 0xEE / 255, blue: 0xE6 / 255)
  static let ink = Color(red: 0x1F / 255, green: 0x1E / 255, blue: 0x1D / 255)
  static let panel = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x27 / 255)
}

extension SessionState {
  var tint: Color {
    switch self {
    case .working: Palette.orange
    case .waiting: Palette.amber
    case .done: Palette.green
    case .error: Palette.red
    case .idle: Palette.cream.opacity(0.5)
    }
  }
}
