import Foundation
import RocketMacCore

/// The folders named after the vendor of any installed app in the locations that hold them,
/// such as Application Support, listed with their children once for all apps.
public struct VendorFolderSnapshot: Sendable {
    public let folders: [VendorFolder]

    /// - Parameter candidates: Items of the leftover locations that no app claims by itself.
    public init(candidates: [LeftoverCandidate], apps: [AppBundleInfo], reader: any DirectoryReading) {
        let vendors = Set(apps.map(VendorIdentity.init(app:)))
        folders = candidates
            .filter(\.location.searchesVendorFolders)
            .filter { candidate in
                vendors.contains { $0.confidence(inFolderNamed: candidate.url.lastPathComponent) != nil }
            }
            .compactMap { candidate in
                guard let children = try? reader.childItems(of: candidate.url), !children.isEmpty else { return nil }
                return VendorFolder(url: candidate.url, location: candidate.location, children: children)
            }
    }
}
