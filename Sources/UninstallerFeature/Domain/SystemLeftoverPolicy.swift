import Foundation

/// Decides which items the uninstaller may move with the administrator password: only those
/// inside the system leftover locations, such as `/Library/LaunchDaemons`, never the locations
/// themselves, and never anything in `/System`.
public struct SystemLeftoverPolicy: Sendable {
    private static let forbiddenRoot = "/System/"
    /// Path components that would lead out of a folder.
    private static let relativeComponents: Set<String> = [".", ".."]

    private let rootPaths: [String]

    /// Paths are compared as written, without resolving links: `standardizedFileURL` would turn
    /// `/private/var` into `/var` only when the item exists.
    public init(locations: [LeftoverLocation]) {
        rootPaths = locations.map(\.url.path)
    }

    public func allows(_ url: URL) -> Bool {
        let path = url.path
        guard url.isFileURL,
              !path.hasPrefix(Self.forbiddenRoot),
              Self.relativeComponents.isDisjoint(with: url.pathComponents)
        else { return false }
        return rootPaths.contains { path.hasPrefix($0 + "/") }
    }
}
