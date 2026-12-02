import Foundation

/// Repo name, branch and linked-worktree info for a session's cwd, read straight from `.git` (no `git` process).
struct GitInfo: Equatable {
  /// Main repository's folder name (for a linked worktree: the repo it belongs to, not the worktree folder).
  var repo: String
  var branch: String
  /// Folder name of the linked worktree; `nil` in the main checkout.
  var worktree: String?

  init?(cwd: String) {
    guard !cwd.isEmpty else { return nil }
    let fileManager = FileManager.default
    var dir = URL(fileURLWithPath: cwd)
    // Walk up to the checkout root: the first folder holding a `.git` (directory, or file for worktrees/submodules).
    while true {
      let dotGit = dir.appendingPathComponent(".git")
      var isDirectory: ObjCBool = false
      if fileManager.fileExists(atPath: dotGit.path, isDirectory: &isDirectory) {
        var gitDir = dotGit
        var repoRoot = dir
        var worktree: String?
        if !isDirectory.boolValue {
          // "gitdir: /repo/.git/worktrees/<name>" (relative paths are relative to the checkout).
          guard let text = try? String(contentsOf: dotGit, encoding: .utf8),
                text.hasPrefix("gitdir:") else { return nil }
          let path = text.dropFirst(7).trimmingCharacters(in: .whitespacesAndNewlines)
          gitDir = URL(fileURLWithPath: path, relativeTo: dir).standardizedFileURL
          if gitDir.deletingLastPathComponent().lastPathComponent == "worktrees" {
            repoRoot = gitDir.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            worktree = dir.lastPathComponent
          }
        }
        let head = (try? String(contentsOf: gitDir.appendingPathComponent("HEAD"), encoding: .utf8))?
          .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.repo = repoRoot.lastPathComponent
        self.branch = head.hasPrefix("ref: refs/heads/") ? String(head.dropFirst(16)) : "detached @ \(head.prefix(7))"
        self.worktree = worktree
        return
      }
      let parent = dir.deletingLastPathComponent()
      if parent.path == dir.path { return nil }
      dir = parent
    }
  }

  /// Subtitle under the project name: the branch, plus the worktree folder when it says something the branch doesn't.
  var label: String {
    guard let worktree, worktree != branch.replacingOccurrences(of: "/", with: "-") else { return branch }
    return "\(branch) · worktree \(worktree)"
  }
}
