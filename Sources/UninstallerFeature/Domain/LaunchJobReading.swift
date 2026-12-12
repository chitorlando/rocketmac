import Foundation
import RocketMacCore

/// Reads the job a launchd property list declares.
public protocol LaunchJobReading: Sendable {
    /// `nil` when the file can't be read or declares no job.
    func job(at url: URL) -> LaunchJobDefinition?
}

/// `LaunchJobReading` that parses the property list on disk.
public struct PlistLaunchJobReader: LaunchJobReading {
    public init() {}

    public func job(at url: URL) -> LaunchJobDefinition? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return LaunchPlistParser.job(from: data)
    }
}
