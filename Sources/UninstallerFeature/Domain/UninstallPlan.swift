import Foundation
import RocketMacCore

/// What uninstalling the selected items involves: the apps whose Privacy & Security permissions
/// to reset, what the user can move to the Trash, what needs the administrator password, and
/// which launchd jobs to unload first.
public struct UninstallPlan: Equatable, Sendable {
    /// Bundles and leftovers in the user's own folders.
    public let userItems: [CleanableItem]
    /// Launchd property lists among `userItems`, whose jobs are unloaded before they go.
    public let userLaunchJobs: [Leftover]
    /// Leftovers in folders shared by every user, moved behind one password prompt.
    public let systemLeftovers: [Leftover]
    /// Apps to remove from Privacy & Security before they go to the Trash.
    public let privacyResets: [AppBundleInfo]
    /// The app bundles among `userItems`, which go in the administrator batch when the user
    /// can't move them.
    public let appBundles: [CleanableItem]

    public init(
        userItems: [CleanableItem],
        userLaunchJobs: [Leftover] = [],
        systemLeftovers: [Leftover] = [],
        privacyResets: [AppBundleInfo] = [],
        appBundles: [CleanableItem] = []
    ) {
        self.userItems = userItems
        self.userLaunchJobs = userLaunchJobs
        self.systemLeftovers = systemLeftovers
        self.privacyResets = privacyResets
        self.appBundles = appBundles
    }

    /// Sorts the selected items of the listed apps by who can remove them.
    ///
    /// - Parameter privacyResets: Apps to remove from Privacy & Security first.
    public init(items: [CleanableItem], of apps: [InstalledApp], privacyResets: [AppBundleInfo] = []) {
        var leftovers: [URL: Leftover] = [:]
        for leftover in apps.flatMap(\.leftovers) {
            leftovers[leftover.item.url] = leftover
        }
        let bundleURLs = Set(apps.map(\.bundle.url))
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
        self.init(
            userItems: userItems,
            userLaunchJobs: userLaunchJobs,
            systemLeftovers: systemLeftovers,
            privacyResets: privacyResets,
            appBundles: userItems.filter { bundleURLs.contains($0.url) }
        )
    }

    public var isEmpty: Bool { userItems.isEmpty && systemLeftovers.isEmpty && privacyResets.isEmpty }
}
