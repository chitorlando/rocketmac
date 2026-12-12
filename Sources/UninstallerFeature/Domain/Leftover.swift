import RocketMacCore

/// A file or folder an app keeps in the user's Library, or in a folder shared by every user.
public struct Leftover: Identifiable, Hashable, Sendable {
    public let item: CleanableItem
    public let kind: LeftoverKind
    /// Whether moving it to the Trash needs the administrator password, as in `/Library`.
    public let needsAdministrator: Bool
    /// The `Label` of the job it declares, when it is a launchd property list, so the job can
    /// be unloaded before it goes.
    public let launchJobLabel: String?
    /// How sure the match to the app is. Only clear matches are selected with the app.
    public let confidence: LeftoverConfidence

    public var id: CleanableItem.ID { item.id }

    public init(
        item: CleanableItem,
        kind: LeftoverKind,
        needsAdministrator: Bool = false,
        launchJobLabel: String? = nil,
        confidence: LeftoverConfidence = .clear
    ) {
        self.item = item
        self.kind = kind
        self.needsAdministrator = needsAdministrator
        self.launchJobLabel = launchJobLabel
        self.confidence = confidence
    }
}
