import SwiftUI

/// Static template image of the bot for the menu bar.
enum MenuBarIcon {
  @MainActor static let image: NSImage = {
    let content = Canvas { context, size in
      ClawdSprite.draw(in: &context, unit: size.width / 16, mood: .idle, time: 1, mono: true)
    }
    .frame(width: 20, height: 20 * ClawdSprite.aspectRatio)
    let renderer = ImageRenderer(content: content)
    renderer.scale = 2
    let image = renderer.nsImage ?? NSImage()
    image.isTemplate = true
    return image
  }()
}
