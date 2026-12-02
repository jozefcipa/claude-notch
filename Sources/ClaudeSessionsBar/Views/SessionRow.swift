import SwiftUI

struct SessionRow: View {
  let session: Session
  @State private var isHovering = false

  private var opensITerm: Bool { session.canFocusITerm }

  var body: some View {
    let tint = session.state.tint
    HStack(spacing: 10) {
      ClawdView(mood: session.state, width: 34)
      VStack(alignment: .leading, spacing: 2) {
        Text(session.project).font(.system(size: 13, weight: .semibold)).lineLimit(1)
        Text(session.detail)
          .font(.system(size: 11)).foregroundStyle(Palette.cream.opacity(0.55)).lineLimit(1)
      }
      Spacer(minLength: 6)
      VStack(alignment: .trailing, spacing: 3) {
        StatusPill(text: session.state.title, tint: tint)
        TimelineView(.periodic(from: .now, by: 5)) { timeline in
          Text(session.updatedAt.formatted(.relative(presentation: .named, unitsStyle: .abbreviated).locale(.current)))
            .id(timeline.date)
            .font(.system(size: 10)).foregroundStyle(Palette.cream.opacity(0.4))
        }
      }
    }
    .padding(10)
    .background(isHovering && opensITerm ? Palette.panel.opacity(0.7).mix(with: Palette.cream, by: 0.06) : Palette.panel,
                in: RoundedRectangle(cornerRadius: 12))
    .overlay(RoundedRectangle(cornerRadius: 12).stroke(tint.opacity(session.state == .idle ? 0.1 : 0.35), lineWidth: 1))
    .contentShape(RoundedRectangle(cornerRadius: 12))
    .onHover { isHovering = $0 }
    .pointerStyle(opensITerm ? .link : nil)
    .onTapGesture {
      if opensITerm { TerminalFocus.focusITerm(tty: session.tty, sessionID: session.itermSessionID) }
    }
    .help(opensITerm ? "Open in iTerm" : "")
  }
}
