import Foundation

/// Decides which app bundles the uninstaller may move with the administrator password: only an
/// app inside the application folders it searches, such as `/Applications`, and not inside
/// another app. `/System/Applications` and any other path are never allowed.
public struct AppBundlePolicy: Sendable {
    private static let forbiddenRoot = "/System/"
    private static let appExtension = "app"
    private static let relativeComponents: Set<String> = [".", ".."]

    private let rootPaths: [String]

    public init(applicationFolders: [URL]) {
        rootPaths = applicationFolders.map(\.path)
    }

    public func allows(_ url: URL) -> Bool {
        let path = url.path
        guard url.isFileURL,
              url.pathExtension.lowercased() == Self.appExtension,
              !path.hasPrefix(Self.forbiddenRoot),
              Self.relativeComponents.isDisjoint(with: url.pathComponents),
              !url.pathComponents.dropLast().contains(where: { ($0 as NSString).pathExtension.lowercased() == Self.appExtension })
        else { return false }
        return rootPaths.contains { path.hasPrefix($0 + "/") }
    }
}
