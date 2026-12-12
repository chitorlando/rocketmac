import Foundation
import RocketMacCore

/// What uninstalling the selected items involves: what the user can move to the Trash, what
/// needs the administrator password, and which launchd jobs to unload first.
public struct UninstallPlan: Equatable, Sendable {
    /// Bundles and leftovers in the user's own folders.
    public let userItems: [CleanableItem]
    /// Launchd property lists among `userItems`, whose jobs are unloaded before they go.
    public let userLaunchJobs: [Leftover]
    /// Leftovers in folders shared by every user, moved behind one password prompt.
    public let systemLeftovers: [Leftover]

    public init(userItems: [CleanableItem], userLaunchJobs: [Leftover] = [], systemLeftovers: [Leftover] = []) {
        self.userItems = userItems
        self.userLaunchJobs = userLaunchJobs
        self.systemLeftovers = systemLeftovers
    }

    /// Sorts the selected items of the listed apps by who can remove them.
    public init(items: [CleanableItem], of apps: [InstalledApp]) {
        var leftovers: [URL: Leftover] = [:]
        for leftover in apps.flatMap(\.leftovers) {
            leftovers[leftover.item.url] = leftover
        }
        var userItems: [CleanableItem] = []
        var userLaunchJobs: [Leftover] = []
        var systemLeftovers: [Leftover] = []
        for item in items {
            let leftover = leftovers[item.url]
            if let leftover, leftover.needsAdministrator {
                systemLeftovers.append(leftover)
                continue
            }
            userItems.append(item)
            if let leftover, leftover.launchJobLabel != nil {
                userLaunchJobs.append(leftover)
            }
        }
        self.init(userItems: userItems, userLaunchJobs: userLaunchJobs, systemLeftovers: systemLeftovers)
    }

    public var isEmpty: Bool { userItems.isEmpty && systemLeftovers.isEmpty }
}
