import RocketMacCore

/// A group of an app's items shown together in the detail pane:
/// the app bundle first, then its leftovers grouped by kind.
public struct AppItemSection: Identifiable, Hashable, Sendable {
    public enum Category: Hashable, Sendable {
        case application
        case leftover(LeftoverKind)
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

    /// The bundle, then one section per leftover kind that has items, in `LeftoverKind` order.
    public static func sections(of app: InstalledApp) -> [AppItemSection] {
        let leftoverSections = LeftoverKind.allCases.compactMap { kind -> AppItemSection? in
            let leftovers = app.leftovers.filter { $0.kind == kind }
            return leftovers.isEmpty ? nil : AppItemSection(category: .leftover(kind), leftovers: leftovers)
        }
        return [AppItemSection(category: .application, items: [app.bundle])] + leftoverSections
    }

    private init(category: Category, leftovers: [Leftover]) {
        self.init(
            category: category,
            items: leftovers.map(\.item),
            possibleMatchIDs: Set(leftovers.filter { $0.confidence == .possible }.map(\.id))
        )
    }
}
