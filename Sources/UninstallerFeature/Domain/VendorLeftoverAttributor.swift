import Foundation

/// Finds what an app keeps inside the folders of its vendor, such as `Logi/LGHUB` for
/// Logitech G HUB, and decides whether to offer the whole folder or only those items.
///
/// The children of a vendor folder match by bundle ID, by a name that extends it, or by the
/// app's name or the name of its executable. The whole folder is offered when everything in it
/// is the app's, or when the rest are only files every app of the vendor shares, such as
/// `machine_identifier`, and no other app of that vendor is installed. Otherwise only the
/// app's own items are.
///
/// In the user's Library, what is found this way is only a possible match, listed but not
/// selected with the app: the folder may hold the user's own data, such as a browser profile.
/// In the system folders, a vendor recognized by the bundle ID is a clear match.
public struct VendorLeftoverAttributor: Sendable {
    /// Rules the children of a vendor folder match by.
    public static let childRules: [MatchRule] = [.bundleID, .bundleIDPrefix, .appName, .executableName]
    /// Files the system adds to any folder, which say nothing about who owns it.
    static let ignoredNames: Set<String> = [".ds_store", ".localized"]
    /// Files the apps of a vendor share, which lose their use with the vendor's last app.
    static let sharedVendorNames: Set<String> = ["machine_identifier", "machine_id"]

    public init() {}

    public func attribute(
        _ folders: [VendorFolder],
        to apps: [AppBundleInfo]
    ) -> [AppBundleInfo.ID: [LeftoverCandidate]] {
        var result: [AppBundleInfo.ID: [LeftoverCandidate]] = [:]
        for folder in folders {
            for (appID, candidates) in attribute(folder, to: apps) {
                result[appID, default: []] += candidates
            }
        }
        return result
    }

    private func attribute(_ folder: VendorFolder, to apps: [AppBundleInfo]) -> [AppBundleInfo.ID: [LeftoverCandidate]] {
        let folderName = folder.url.lastPathComponent
        let vendorApps = apps.compactMap { app in
            VendorIdentity(app: app).confidence(inFolderNamed: folderName).map { (app: app, confidence: $0) }
        }
        let children = folder.children.filter { !Self.ignoredNames.contains($0.lastPathComponent.lowercased()) }
        let owned = owners(of: children, among: vendorApps.map(\.app))
        let vendorBundleIDs = Set(vendorApps.map { $0.app.bundleID.lowercased() })

        var result: [AppBundleInfo.ID: [LeftoverCandidate]] = [:]
        for (app, confidence) in vendorApps {
            let own = children.filter { owned[$0]?.contains(app.id) == true }
            guard !own.isEmpty else { continue }
            let rest = children.filter { !own.contains($0) }
            let isOnlyApp = vendorBundleIDs == [app.bundleID.lowercased()]
            let offersWholeFolder = rest.isEmpty
                || (isOnlyApp && rest.allSatisfy { Self.sharedVendorNames.contains($0.lastPathComponent.lowercased()) })
            let urls = offersWholeFolder ? [folder.url] : own
            let found = folder.location.scope == .user ? .possible : confidence
            result[app.id] = urls.map { LeftoverCandidate(url: $0, location: folder.location, confidence: found) }
        }
        return result
    }

    /// The apps each child belongs to: those with the strongest match, as the Library's own
    /// items are attributed.
    private func owners(of children: [URL], among apps: [AppBundleInfo]) -> [URL: Set<AppBundleInfo.ID>] {
        var owners: [URL: Set<AppBundleInfo.ID>] = [:]
        for child in children {
            let matches = apps.compactMap { app in
                LeftoverMatcher
                    .strength(of: child.lastPathComponent, for: app, rules: Self.childRules)
                    .map { (app: app, strength: $0) }
            }
            guard let best = matches.map(\.strength).max() else { continue }
            owners[child] = Set(matches.filter { $0.strength == best }.map(\.app.id))
        }
        return owners
    }
}
