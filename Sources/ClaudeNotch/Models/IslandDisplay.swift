/// What the notch island should show right now.
struct IslandDisplay: Equatable {
  /// The session this display is about.
  var session: Session
  /// `true`: the full activity pill; `false`: only the pulsing outline around the notch.
  var isPill: Bool

  var state: SessionState { session.state }
}
