import RocketMacCore

/// A group of an app's items shown together in the detail pane: the app bundle first, then
/// its leftovers in the user's Library grouped by kind, then those in folders shared by every
/// user, which need the administrator password.
public struct AppItemSection: Identifiable, Hashable, Sendable {
    public enum Category: Hashable, Sendable {
        case application
        case leftover(LeftoverKind)
        /// Leftovers in folders shared by every user, such as `/Library`, whatever their kind.
        case systemLeftovers
    }

    public let category: Category
    public let items: [CleanableItem]
    /// Items that only possibly belong to the app, which selecting it leaves out.
    public let possibleMatchIDs: Set<CleanableItem.ID>

    public var id: Category { category }
    public var totalSize: Int64 { items.totalSize }

    public init(category: Category, items: [CleanableItem], possibleMatchIDs: Set<CleanableItem.ID> = []) {
        self.category = category
        self.items = items
        self.possibleMatchIDs = possibleMatchIDs
    }

    /// The bundle, then one section per kind of user leftover that has items, in
    /// `LeftoverKind` order, then the system leftovers, if any, in that order too.
    public static func sections(of app: InstalledApp) -> [AppItemSection] {
        let userLeftovers = app.leftovers.filter { !$0.needsAdministrator }
        let leftoverSections = LeftoverKind.allCases.compactMap { kind -> AppItemSection? in
            let leftovers = userLeftovers.filter { $0.kind == kind }
            return leftovers.isEmpty ? nil : AppItemSection(category: .leftover(kind), leftovers: leftovers)
        }
        let systemLeftovers = LeftoverKind.allCases.flatMap { kind in
            app.leftovers.filter { $0.needsAdministrator && $0.kind == kind }
        }
        let systemSection = systemLeftovers.isEmpty
            ? []
            : [AppItemSection(category: .systemLeftovers, leftovers: systemLeftovers)]
        return [AppItemSection(category: .application, items: [app.bundle])] + leftoverSections + systemSection
    }

    private init(category: Category, leftovers: [Leftover]) {
        self.init(
            category: category,
            items: leftovers.map(\.item),
            possibleMatchIDs: Set(leftovers.filter { $0.confidence == .possible }.map(\.id))
        )
    }
}
