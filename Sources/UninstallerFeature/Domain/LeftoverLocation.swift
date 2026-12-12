import Foundation

/// A Library folder whose direct children may belong to apps, and how to recognize them.
public struct LeftoverLocation: Hashable, Sendable {
    public let url: URL
    public let kind: LeftoverKind
    public let rules: [MatchRule]
    public let scope: LeftoverScope
    /// Whether folders named after a vendor, such as `Logi`, are searched for the app's items too.
    public let searchesVendorFolders: Bool

    public init(
        url: URL,
        kind: LeftoverKind,
        rules: [MatchRule],
        scope: LeftoverScope = .user,
        searchesVendorFolders: Bool = false
    ) {
        self.url = url
        self.kind = kind
        self.rules = rules
        self.scope = scope
        self.searchesVendorFolders = searchesVendorFolders
    }

    /// Whether moving its items to the Trash needs the administrator password.
    public var needsAdministrator: Bool { scope == .system }
}
