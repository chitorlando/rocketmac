import Foundation
import RocketMacCore

/// Finds every app's leftovers: the items of the leftover locations that name the app, then
/// what it keeps inside the folders of its vendor that no app claims by name.
struct LeftoverSearch: Sendable {
    let locations: [LeftoverLocation]
    let reader: any DirectoryReading
    let launchJobs: any LaunchJobReading

    func leftovers(of apps: [AppBundleInfo]) -> [AppBundleInfo.ID: [LeftoverCandidate]] {
        let snapshot = LibrarySnapshot(locations: locations, reader: reader, launchJobs: launchJobs)
        var leftovers = LeftoverAttributor().attribute(snapshot.candidates, to: apps)
        let claimed = Set(leftovers.values.joined().map(\.url))
        let vendorFolders = VendorFolderSnapshot(
            candidates: snapshot.candidates.filter { !claimed.contains($0.url) },
            apps: apps,
            reader: reader
        )
        for (appID, candidates) in VendorLeftoverAttributor().attribute(vendorFolders.folders, to: apps) {
            leftovers[appID, default: []] += candidates
        }
        return leftovers
    }
}
