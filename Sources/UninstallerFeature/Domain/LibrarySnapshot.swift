import Foundation
import RocketMacCore

/// The direct children of every leftover location, listed once and shared by all apps.
/// The launchd property lists among them are read, so their jobs can identify their app.
public struct LibrarySnapshot: Sendable {
    public let candidates: [LeftoverCandidate]

    public init(
        locations: [LeftoverLocation],
        reader: any DirectoryReading,
        launchJobs: any LaunchJobReading = PlistLaunchJobReader()
    ) {
        candidates = locations
            .filter { reader.itemExists(at: $0.url) }
            .flatMap { location in
                ((try? reader.childItems(of: location.url)) ?? []).map { url in
                    LeftoverCandidate(
                        url: url,
                        location: location,
                        launchJob: location.kind.isLaunchJob ? launchJobs.job(at: url) : nil
                    )
                }
            }
    }
}
